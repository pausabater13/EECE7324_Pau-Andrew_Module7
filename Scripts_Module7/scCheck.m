function [ber, evmPct] = scCheck(filename, M, Rs)
% Single-carrier capture (Part B Step 15d): same steps as receiverSC.m from Module 6 (ZF, L = 10),
% with the Module 6 functions in sc_functions/. Prints and returns BER and EVM.
p = addpath("sc_functions/"); cleanup = onCleanup(@() path(p));
txt = fileread("transmitterOFDM.m"); tok = regexp(txt, "bits = \[(.*?)\]", "tokens", "once");
bits = str2num(tok{1}).'; %#ok<ST2NM>
Fs = 20e9; fc = 2.4e9; sps = Fs / Rs; modScheme = "psk";
S = load(filename); yDSO = S.Trace_1_VOLT;
symbolsHeader = symbolMapping([1,1,1,1,0,0,0,0,1,0,1,0,0,1,1,0,0,1].', 2, "psk");
xHeader = iqModulation(pulseShaping(symbolsHeader, sps), fc, Fs);
symbolsPilot = symbolMapping(bits(1 : 60*log2(M)), M, modScheme);
bitsData = bits(1 : 300*log2(M)); symbolsData = symbolMapping(bitsData, M, modScheme);
yFiltered = bandpass(yDSO, [fc - 0.875*Rs, fc + 0.875*Rs], Fs, Steepness=0.95);
nH = numel(xHeader); nP = 70 * sps; nD = 310 * sps;
rFrame = iqDemodulation(frameSynchronization(yFiltered, xHeader, nH + nP + nD), fc, Fs, Rs);
phi = angle(sum(correlationReceiver(rFrame(1:nH), sps, numel(symbolsHeader)) .* conj(symbolsHeader)));
rFrame = rFrame * exp(-1j*phi);
sp = correlationReceiver(rFrame(nH + (1:nP)), sps, 60);
sd = correlationReceiver(rFrame(nH + nP + (1:nD)), sps, 300);
sym = equalization(sd, sp, symbolsPilot, "zf", 10);
ber = mean(bitsData ~= symbolDemapping(sym, M, modScheme));
evmPct = rms(abs(sym - symbolsData)) * 100;
fprintf("%s: BER %.2e  EVM %.1f%%\n", filename, ber, evmPct);
end
