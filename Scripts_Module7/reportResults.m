% Part B Steps 14-15: all tables and figures of the report from the bench captures, in one run.
% Run from Scripts_Module7 after copying the captures (bench sheet v2). Missing captures are skipped.
%   ../tables/ofdm_ber.tex    Table ofdm   (Step 15c)
%   ../tables/ofdm_extra.tex  Table extra  (Steps 14, 15a-iii, 15d)
%   ../figures/spectrum_nfft.pdf, spectrum_osf.pdf, rx_16qam.pdf
clear(); close("all"); addpath("functions/");
B = 25e6; Fs = 20e9; fc = 2.4e9;
rate = @(N, CP, M) (N - 1) * log2(M) * B / (N + CP) / 1e6;

% Table ofdm: 16-QAM, osf 3
runs = {"wireless_1p5m",16,0; "wireless_1p5m",16,4; "wireless_1p5m",16,8; ...
        "wireless_1p5m",32,0; "wireless_1p5m",32,1; "wireless_1p5m",32,2; "wireless_1p5m",32,4; "wireless_1p5m",32,8; ...
        "wireless_1p5m",64,0; "wireless_1p5m",64,4; "wireless_1p5m",64,8; ...
        "wireless_3m",32,0; "wireless_3m",32,4; "wireless_3m",64,0; "wireless_3m",64,4};
label = struct("wired", "Wired", "wireless_1p5m", "1.5 m", "wireless_3m", "3 m");
fid = fopen("../tables/ofdm_ber.tex", "w"); nRows = 0;
for k = 1 : size(runs, 1)
    [setup, N, CP] = runs{k, :};
    f = capture(setup, sprintf("ofdm_16qam_N%d_CP%d", N, CP)); if f == "", continue; end
    [ber, ~, evm] = checkCapture(f, 16, "qam", N, CP);
    fprintf(fid, "%s & %d & %d & %.1f & %.1e & %.1f \\\\\n", label.(setup), N, CP, rate(N, CP, 16), ber, evm); nRows = nRows + 1;
end
if nRows == 0, fprintf(fid, "\\multicolumn{6}{c}{\\meas{no 1.5 m / 3 m captures yet}} \\\\\n"); end
fclose(fid);

% Table extra
fid = fopen("../tables/ofdm_extra.tex", "w");
% SG clock fixed at 75 MHz, so the bandwidth is B = 75 MHz / osf of the file.
extra = {"wired","ofdm_16qam_N32_CP4","OFDM 16-QAM, wired",16,"qam",3; ...
         "wireless_1p5m","ofdm_16qam_N32_CP4_osf2","OFDM 16-QAM, osf 2 ($B$ = 37.5 MHz)",16,"qam",2; ...
         "wireless_1p5m","ofdm_16qam_N32_CP4","OFDM 16-QAM, osf 3 ($B$ = 25 MHz)",16,"qam",3; ...
         "wireless_1p5m","ofdm_16qam_N32_CP4_osf4","OFDM 16-QAM, osf 4 ($B$ = 18.75 MHz)",16,"qam",4; ...
         "wireless_1p5m","ofdm_16psk_N32_CP4","OFDM 16-PSK",16,"psk",3};
for k = 1 : size(extra, 1)
    [setup, name, txt, M, sch, o] = extra{k, :};
    f = capture(setup, name); if f == "", continue; end
    Bk = 75e6 / o;
    [ber, ~, evm] = checkCapture(f, M, sch, 32, 4, Bk);
    fprintf(fid, "%s & %s & %.1f & %.1e & %.1f \\\\\n", txt, label.(setup), (32 - 1) * log2(M) * Bk / 36 / 1e6, ber, evm);
end
% The SC frame (32.6 us) does not always fit whole in 50 us: use the first acquisition that decodes.
for f = "captures/wireless_1p5m/sc_16psk_12.5SR" + ["", "_a", "_b"] + ".mat"
    if ~isfile(f), continue; end
    try
        [ber, evm] = scCheck(f, 16, 12.5e6);
        fprintf(fid, "SC 16-PSK, 12.5 MBd & 1.5 m & %.1f & %.1e & %.1f \\\\\n", 4 * 12.5, ber, evm);
        break
    catch
        fprintf("%s: frame not complete, trying the next acquisition\n", f);
    end
end
fclose(fid);

% Figures: spectrum of the received signal moved to baseband (no lowpass, so the images stay visible)
spectrumFigure("spectrum_nfft", {"ofdm_16qam_N16_CP4","ofdm_16qam_N32_CP4","ofdm_16qam_N64_CP4"}, ...
               ["$N_\mathrm{FFT}$ = 16", "32", "64"]);
spectrumFigure("spectrum_osf", {"ofdm_16qam_N32_CP4_osf2","ofdm_16qam_N32_CP4","ofdm_16qam_N32_CP4_osf4"}, ...
               ["osf 2 (37.5 MHz)", "osf 3 (25 MHz)", "osf 4 (18.75 MHz)"]);

% Figure: received constellations, wired and 1.5 m
figure(Position=[100 100 700 330]); t = tiledlayout(1, 2, TileSpacing="compact");
for s = ["wired", "wireless_1p5m"]
    nexttile; f = capture(s, "ofdm_16qam_N32_CP4");
    if f ~= "", [~, ~, ~, sym] = checkCapture(f, 16, "qam", 32, 4); plot(sym, "."); hold("on"); end
    plot(qammod(0:15, 16, UnitAveragePower=true), "kx", LineWidth=2, MarkerSize=10);
    axis("equal"); xlim([-1.5 1.5]); ylim([-1.5 1.5]); xlabel("I"); ylabel("Q"); title(label.(s));
end
exportgraphics(t, "../figures/rx_16qam.pdf", ContentType="vector");

function f = capture(setup, name)
    f = sprintf("captures/%s/%s", setup, name);
    if isfile(f + ".mat"), f = f + ".mat"; elseif isfile(f + "_a.mat"), f = f + "_a.mat"; else, f = ""; end
end

function spectrumFigure(out, names, legends)
    Fs = 20e9; fc = 2.4e9;
    figure(Position=[100 100 650 300]); hold("on");
    for k = 1 : numel(names)
        f = capture("wireless_1p5m", names{k}); if f == "", continue; end
        S = load(f); y = S.Trace_1_VOLT; n = (0 : numel(y) - 1).';
        [P, fr] = frequencyDomain(2 * y .* exp(-1j * 2 * pi * fc * n / Fs), Fs, "double");
        keep = abs(fr) < 150e6;
        plot(fr(keep) / 1e6, 10 * log10(P(keep) / max(P(keep))), DisplayName=legends(k));
    end
    xlabel("Frequency (MHz)"); ylabel("Normalized power (dB)"); ylim([-80 5]); grid("on");
    legend(Interpreter="latex", Location="south", Orientation="horizontal");
    exportgraphics(gcf, "../figures/" + out + ".pdf", ContentType="vector");
end
