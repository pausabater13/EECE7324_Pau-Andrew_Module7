% Sanity check suggested in Part B: ofdmModulation() straight into ofdmDemodulation(), no channel.
addpath("functions/");
nFFT = 32; nCP = 4; osf = 3; n = 14;
s = qammod(randi([0 15], (nFFT-1)*n, 1), 16, UnitAveragePower=true);
r = ofdmDemodulation(ofdmModulation(s, nFFT, n, nCP, osf), nFFT, n, nCP, osf);
fprintf("max |error| = %.2e\n", max(abs(r(:) / (r(:) \ s) - s)));
