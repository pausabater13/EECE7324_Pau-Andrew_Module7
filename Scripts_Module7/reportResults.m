% Writes the rows of Table ofdm (Part B Step 15c) from the bench captures, with checkCapture.m.
% Run from Scripts_Module7 after copying the captures. Missing captures are skipped.
B = 25e6;
% {setup, nFFT, nCP}, all 16-QAM, osf 3 (bench sheet v2 runs 2-12 and 17-20)
runs = {"wireless_1p5m",16,0; "wireless_1p5m",16,4; "wireless_1p5m",16,8; ...
        "wireless_1p5m",32,0; "wireless_1p5m",32,1; "wireless_1p5m",32,2; "wireless_1p5m",32,4; "wireless_1p5m",32,8; ...
        "wireless_1p5m",64,0; "wireless_1p5m",64,4; "wireless_1p5m",64,8; ...
        "wireless_3m",32,0; "wireless_3m",32,4; "wireless_3m",64,0; "wireless_3m",64,4};
label = struct("wireless_1p5m", "1.5 m", "wireless_3m", "3 m");

fid = fopen("../tables/ofdm_ber.tex", "w");
for k = 1 : size(runs, 1)
    [setup, nFFT, nCP] = runs{k, :};
    f = sprintf("captures/%s/ofdm_16qam_N%d_CP%d", setup, nFFT, nCP);
    if isfile(f + ".mat"), f = f + ".mat"; elseif isfile(f + "_a.mat"), f = f + "_a.mat"; else, continue; end
    [ber, ~, evm] = checkCapture(f, 16, "qam", nFFT, nCP);
    R = (nFFT - 1) * 4 * B / (nFFT + nCP) / 1e6;
    fprintf(fid, "%s & %d & %d & %.1f & %.1e & %.1f \\\\\n", label.(setup), nFFT, nCP, R, ber, evm);
end
fclose(fid);
