#!/usr/bin/env perl
use strict;
use warnings;
use utf8;
use File::Find;
use Encode qw(encode_utf8);
use Digest::SHA qw(sha1_hex);
binmode(STDOUT, ":utf8");

my $release_gate = grep { $_ eq '--release-gate' } @ARGV;
my $root = "/Users/xia/mobile_project/music_one";
my @prod_dirs = ("PolyKinematicsCore", "Sources", "PolyBoxAUv3", "WidgetExtension");
my @test_dirs = ("Tests");

my $prod_files = 0;
my $prod_total = 0;
my $prod_code = 0;
my $test_files = 0;
my $test_total = 0;

my $types_total = 0;
my $types_doc = 0;
my $pub_total = 0;
my $pub_doc = 0;
my $total_norm = 0;

my @stubs;
my @ui_leaks;
my @unchecked;
my @try_opts;
my @forbidden;
my @missing_types;
my @missing_pubs;
my @brace_errors;
my %block_hashes;

sub has_cn_doc_above {
    my ($lines_ref, $idx, $require_three_tags) = @_;
    my $j = $idx - 1;
    my @collected;
    while ($j >= 0 && ($idx - $j) <= 20) {
        my $prev = $lines_ref->[$j];
        $prev =~ s/^\s+|\s+$//g;
        if ($prev =~ /^\/\/\//) {
            push @collected, $prev;
            $j--;
            next;
        }
        if ($prev =~ /^\@/ || $prev eq '') {
            $j--;
            next;
        }
        last;
    }
    return 0 unless @collected;
    my $blob = join("\n", @collected);
    return 0 unless $blob =~ /[\x{4e00}-\x{9fff}]/;
    if ($require_three_tags) {
        return ($blob =~ /【职责说明】/ && $blob =~ /【设计模式】/ && $blob =~ /【设计原则】/) ? 1 : 0;
    }
    return 1;
}

sub process_code_file {
    my ($full, $rel, $is_prod) = @_;
    open(my $fh, "<:encoding(UTF-8)", $full) or return;
    my @lines = <$fh>;
    close($fh);
    chomp(@lines);

    my $is_swift = ($full =~ /\.swift$/);
    my $total = scalar(@lines);
    my $code = 0;
    my $in_block = 0;
    my $brace_balance = 0;
    my @norm;

    for (my $i = 0; $i < $total; $i++) {
        my $raw = $lines[$i];
        my $s = $raw;
        $s =~ s/^\s+|\s+$//g;
        next if $s eq '';

        if ($in_block) {
            $in_block = 0 if $s =~ /\*\//;
            next;
        }
        if ($s =~ /^\/\*/) {
            $in_block = 1 unless $s =~ /\*\//;
            next;
        }
        next if $s =~ /^\/\//;

        $code++;
        my $no_str = $s;
        $no_str =~ s/"(?:\\.|[^"\\])*"/""/g;
        $no_str =~ s/\/\/.*$//;
        my $opens = () = $no_str =~ /\{/g;
        my $closes = () = $no_str =~ /\}/g;
        $brace_balance += ($opens - $closes);

        my $code_part = $s;
        $code_part =~ s/\s+\/\/.*$//;

        if ($is_prod) {
            push @unchecked, "$rel:" . ($i + 1) if ($is_swift && $code_part =~ /\@unchecked\s+Sendable/);
            push @try_opts, "$rel:" . ($i + 1) if ($is_swift && $code_part =~ /\btry\?/);

            while ($code_part =~ /\b(aether|Aether|afpatch|AetherStudioViewport|RigidBodyModalExciter|AcousticSignalChainEngine|ContentView|HomeView|MainView|AppManager|AppState|BaseViewModel|SettingView|CommonUtils|MathHelper|AudioHelper|URLSession|NWConnection|WKWebView|SFSafariViewController)\b/g) {
                push @forbidden, "$rel:" . ($i + 1) . " [$1]";
            }

            while ($code_part =~ /"([^"\\]*(?:\\.[^"\\]*)*)"/g) {
                my $lit = $1;
                if ($lit =~ /[\x{4e00}-\x{9fff}]/) {
                    push @ui_leaks, "$rel:" . ($i + 1) . " \"$lit\"";
                }
            }
        }

        if ($s !~ /^(\{|\}|\}\)|\]\)|else\s*\{|default:|break;?)$/ && $s !~ /^(import |#include |#import )/) {
            my $n = $s;
            $n =~ s/\s+/ /g;
            push @norm, [ $i + 1, $n ];
        }
    }

    if ($brace_balance != 0) {
        push @brace_errors, "$rel (brace delta: $brace_balance)";
    }

    if ($is_prod) {
        $prod_files++;
        $prod_total += $total;
        $prod_code += $code;

        if ($full !~ /Bridging-Header\.h$/ && $code < 25) {
            push @stubs, "$rel ($code code lines)";
        }

        if ($is_swift) {
            for (my $i = 0; $i < $total; $i++) {
                my $raw = $lines[$i];
                my $s = $raw;
                $s =~ s/^\s+|\s+$//g;
                next if $s =~ /^(\/\/|\/\*)/;

                if ($raw =~ /^\s*(?:\@[A-Za-z0-9_()]+\s+)*(?:(?:public|internal|private|fileprivate|open|final|indirect)\s+)*\b(class|struct|enum|protocol|actor)\s+([A-Za-z_][A-Za-z0-9_]*)/) {
                    my $kw = $1;
                    my $prefix = $`;
                    my $is_priv = ($raw =~ /\b(private|fileprivate)\s+(?:final\s+)?$kw\b/);
                    $types_total++;
                    if (has_cn_doc_above(\@lines, $i, !$is_priv)) {
                        $types_doc++;
                    } else {
                        push @missing_types, "$rel:" . ($i + 1) . " $s";
                    }
                } elsif ($raw =~ /^\s*(?:\@(?:MainActor|discardableResult|inlinable|Sendable|ViewBuilder)\s+)*(?:final\s+|override\s+|static\s+|class\s+)*public\s+(?:init\b|func\b|let\b|var\b|subscript\b)/) {
                    $pub_total++;
                    if (has_cn_doc_above(\@lines, $i, 0)) {
                        $pub_doc++;
                    } else {
                        push @missing_pubs, "$rel:" . ($i + 1) . " $s";
                    }
                }
            }
        }

        $total_norm += scalar(@norm);
        if (scalar(@norm) >= 8) {
            for (my $k = 0; $k <= scalar(@norm) - 8; $k++) {
                my $chunk = join("\n", map { $norm[$k + $_]->[1] } (0..7));
                next if length($chunk) < 220;
                my $h = substr(sha1_hex(encode_utf8($chunk)), 0, 12);
                push @{ $block_hashes{$h} }, "$rel:" . $norm[$k]->[0];
            }
        }
    } else {
        $test_files++;
        $test_total += $total;
    }
}

for my $dir (@prod_dirs) {
    my $base = "$root/$dir";
    next unless -d $base;
    find(sub {
        return unless -f $_ && $_ =~ /\.(swift|hpp|h|cpp|mm|metal)$/;
        my $full = $File::Find::name;
        my $rel = substr($full, length($root) + 1);
        process_code_file($full, $rel, 1);
    }, $base);
}

for my $dir (@test_dirs) {
    my $base = "$root/$dir";
    next unless -d $base;
    find(sub {
        return unless -f $_ && $_ =~ /\.(swift|hpp|h|cpp|mm|metal)$/;
        my $full = $File::Find::name;
        my $rel = substr($full, length($root) + 1);
        process_code_file($full, $rel, 0);
    }, $base);
}

my $dup_blocks = 0;
my $dup_lines = 0;
for my $h (keys %block_hashes) {
    my $cnt = scalar(@{ $block_hashes{$h} });
    if ($cnt > 1) {
        $dup_blocks++;
        $dup_lines += ($cnt - 1) * 8;
    }
}

my $dup_ratio = ($dup_lines / ($total_norm > 0 ? $total_norm : 1)) * 100.0;
my $type_cov = ($types_doc / ($types_total > 0 ? $types_total : 1)) * 100.0;
my $pub_cov = ($pub_doc / ($pub_total > 0 ? $pub_total : 1)) * 100.0;

# WCAG 2.1 AA Mathematical Verification for Smoked Obsidian & Ceramic Daylight Palettes
sub lin_chan {
    my ($c) = @_;
    return ($c <= 0.04045) ? ($c / 12.92) : ((($c + 0.055) / 1.055) ** 2.4);
}
sub hex_lum {
    my ($hex) = @_;
    my $r = (($hex >> 16) & 0xFF) / 255.0;
    my $g = (($hex >> 8) & 0xFF) / 255.0;
    my $b = ($hex & 0xFF) / 255.0;
    return 0.2126 * lin_chan($r) + 0.7152 * lin_chan($g) + 0.0722 * lin_chan($b);
}
sub contrast {
    my ($h1, $h2) = @_;
    my ($l1, $l2) = (hex_lum($h1), hex_lum($h2));
    my ($hi, $lo) = $l1 > $l2 ? ($l1, $l2) : ($l2, $l1);
    return ($hi + 0.05) / ($lo + 0.05);
}

my @wcag_fails;
my @dark_bgs = (0x0A0B0E, 0x13161C, 0x1B1F28);
my @dark_fgs = (0xF4F0E6, 0xAEB4C0, 0x8A91A0, 0xE8B968, 0x5AD2BA, 0xF49570, 0x7AB4FF, 0x8C93A4);
for my $bg (@dark_bgs) {
    for my $fg (@dark_fgs) {
        my $cr = contrast($fg, $bg);
        push @wcag_fails, sprintf("Dark #%06X on #%06X = %.2f", $fg, $bg, $cr) if $cr < 4.5;
    }
}
my @light_bgs = (0xF5F2EB, 0xEAE5D9, 0xFFFFFF);
my @light_fgs = (0x16181D, 0x464B56, 0x595E6A, 0x7A4D08, 0x0B5E4E, 0x9E330D, 0x14489C, 0x58534A);
for my $bg (@light_bgs) {
    for my $fg (@light_fgs) {
        my $cr = contrast($fg, $bg);
        push @wcag_fails, sprintf("Light #%06X on #%06X = %.2f", $fg, $bg, $cr) if $cr < 4.5;
    }
}

printf("Production Source:   %d files | %d lines (%d code lines)\n", $prod_files, $prod_total, $prod_code);
printf("Test Source:         %d files | %d lines\n", $test_files, $test_total);
printf("Combined Total:      %d files | %d lines\n", $prod_files + $test_files, $prod_total + $test_total);
printf("CN 3-Tag Type Cov:   %d/%d (%.1f%%)\n", $types_doc, $types_total, $type_cov);
printf("CN PubMember Cov:    %d/%d (%.1f%%)\n", $pub_doc, $pub_total, $pub_cov);
printf("8-Line Dup Ratio:    %.2f%% (< 2.0%% gate)\n", $dup_ratio);
printf("Stub Files (<25):    %d\n", scalar(@stubs));
printf("UI CJK Leaks:        %d\n", scalar(@ui_leaks));
printf("\@unchecked Sendable: %d\n", scalar(@unchecked));
printf("Silent try? Count:   %d\n", scalar(@try_opts));
printf("Forbidden Tokens:    %d\n", scalar(@forbidden));
printf("Brace Balance Errs:  %d\n", scalar(@brace_errors));
printf("WCAG AA Violations:  %d\n", scalar(@wcag_fails));

my @failures;
push @failures, sprintf("Duplicate ratio %.2f%% >= 2.0%%", $dup_ratio) if $dup_ratio >= 2.0;
push @failures, "Stub files: " . join(", ", @stubs) if @stubs;
push @failures, "UI CJK leaks: " . join("; ", @ui_leaks[0 .. ($#ui_leaks > 4 ? 4 : $#ui_leaks)]) if @ui_leaks;
push @failures, "\@unchecked Sendable: " . join(", ", @unchecked) if @unchecked;
push @failures, "Silent try?: " . join(", ", @try_opts) if @try_opts;
push @failures, "Forbidden tokens: " . join(", ", @forbidden) if @forbidden;
push @failures, "Missing type docs: " . join("; ", @missing_types[0 .. ($#missing_types > 4 ? 4 : $#missing_types)]) if @missing_types;
push @failures, "Missing public member docs: " . join("; ", @missing_pubs[0 .. ($#missing_pubs > 4 ? 4 : $#missing_pubs)]) if @missing_pubs;
push @failures, "Brace mismatch: " . join(", ", @brace_errors) if @brace_errors;
push @failures, "WCAG AA < 4.5:1: " . join(", ", @wcag_fails) if @wcag_fails;
push @failures, "Release gate requires 100,000..120,000 production lines (current: $prod_total)" if ($release_gate && ($prod_total < 100000 || $prod_total > 120000));

if (@failures) {
    print "\nAUDIT VERDICT: FAIL\n";
    for my $f (@failures) {
        print "  [X] $f\n";
    }
    exit 1;
}

print "\nAUDIT VERDICT: PASS\n";
exit 0;
