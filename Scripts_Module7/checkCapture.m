function [ber, ser, evmPct, sym, yDSO] = checkCapture(filename, M, modScheme, nFFT, nCP, B)
% Bench check of one DSO capture: same steps as receiverOFDM.m, prints BER, SER and EVM.
% Example: checkCapture("captures/wireless_1p5m/ofdm_16qam_N32_CP4.mat", 16, "qam", 32, 4)
% Optional B: the signal bandwidth, 75 MHz / osf of the transmitter file (37.5e6 for osf 2, 18.75e6 for osf 4).

addpath("functions/");
txt  = fileread("receiverOFDM.m");
tok  = regexp(txt, "bits = \[(.*?)\]", "tokens", "once");
bits = str2num(tok{1}).'; %#ok<ST2NM>

if nargin < 6, B = 25e6; end  % B = SG sample clock / transmitter osf
Fs = 20e9; fc = 2.4e9; osf = Fs / B;
nPilotOFDMsymbols = round(60 / (nFFT-1));
nDataOFDMsymbols  = round(60 * 5 / (nFFT-1));

S = load(filename); yDSO = S.Trace_1_VOLT;
if mod(Fs, B) ~= 0  % e.g. B = 37.5 MHz: resample so the receiver osf is an integer
    Fs2 = B * floor(Fs / B); [p, q] = rat(Fs2 / Fs); yDSO = resample(yDSO, p, q); Fs = Fs2; osf = Fs / B;
end

xHeader      = iqModulation(pulseShaping(symbolMapping([1,1,1,1,0,0,0,0,1,0,1,0,0,1,1,0,0,1].', 2, "psk"), osf), fc, Fs);
symbolsPilot = reshape(symbolMapping(bits(1 : nPilotOFDMsymbols*(nFFT-1)*log2(M)), M, modScheme), nFFT-1, nPilotOFDMsymbols);
bitsData     = bits(1 : nDataOFDMsymbols*(nFFT-1)*log2(M));
symbolsData  = symbolMapping(bitsData, M, modScheme);

yFiltered = bandpass(yDSO, (fc / (Fs/2) + [-1, 1] * B / (Fs/2)));
nHeaderSamples = numel(xHeader);
nPilotSamples  = nPilotOFDMsymbols * (nFFT + nCP) * osf;
nDataSamples   = nDataOFDMsymbols * (nFFT + nCP) * osf;
yFrame = frameSynchronization(yFiltered, xHeader, nHeaderSamples + nPilotSamples + nDataSamples);

rFrame = iqDemodulation(yFrame, fc, Fs, B);
rPilot = rFrame(nHeaderSamples + (1 : nPilotSamples));
rData  = rFrame(nHeaderSamples + nPilotSamples + (1 : nDataSamples));

sym = ofdmEqualization(ofdmDemodulation(rData, nFFT, nDataOFDMsymbols, nCP, osf), ...
                       ofdmDemodulation(rPilot, nFFT, nPilotOFDMsymbols, nCP, osf), symbolsPilot);
bitsRx = symbolDemapping(sym, M, modScheme);

ber = mean(bitsData ~= bitsRx);
ser = mean(bit2int(bitsData, log2(M)) ~= bit2int(bitsRx, log2(M)));
evmPct = rms(abs(sym - symbolsData)) * 100;
fprintf("%s: BER %.2e  SER %.2e  EVM %.1f%%\n", filename, ber, ser, evmPct);
end
