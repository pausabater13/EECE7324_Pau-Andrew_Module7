% Makes all the SG waveform files for the Module 7 bench session in one go.
% OFDM: same steps as transmitterOFDM.m; only M, modScheme, nFFT, nCP and osf change.
%   waveforms/ofdm_<M><scheme>_N<nFFT>_CP<nCP>[_osf<osf>].WAVEFORM, SG sample clock = osf * 25 MHz
% SC (Part B Step 15d): same steps as transmitterSC.m (Module 6) at Rs = 12.5 MBd,
%   B = 1.75 * 12.5 = 21.9 MHz, the closest to 25 MHz with an integer sps at the SG (6) and the DSO (1600).
%   waveforms/sc_16psk_12.5SR.WAVEFORM, SG sample clock 75 MHz

clear(); addpath("functions/");
txt  = fileread("transmitterOFDM.m");
tok  = regexp(txt, "bits = \[(.*?)\]", "tokens", "once");
bits = str2num(tok{1}).'; %#ok<ST2NM>
bitsHeader = [1,1,1,1,0,0,0,0,1,0,1,0,0,1,1,0,0,1].';
B = 25e6;

% {M, modScheme, nFFT, nCP, osf}
cfg = {16,"qam",32,4,3; 16,"qam",32,0,3; 16,"qam",32,1,3; 16,"qam",32,2,3; 16,"qam",32,8,3; ...
       16,"qam",16,4,3; 16,"qam",16,0,3; 16,"qam",16,8,3; ...
       16,"qam",64,4,3; 16,"qam",64,0,3; 16,"qam",64,8,3; ...
       16,"qam",32,4,2; 16,"qam",32,4,4; 16,"psk",32,4,3};

if ~isfolder("waveforms"), mkdir("waveforms"); end
for k = 1 : size(cfg, 1)
    [M, modScheme, nFFT, nCP, osf] = cfg{k, :};
    nPilotOFDMsymbols = round(60 / (nFFT-1));
    nDataOFDMsymbols  = round(60 * 7 / (nFFT-1));

    sHeader = pulseShaping(symbolMapping(bitsHeader, 2, "psk"), osf);
    sPilot  = ofdmModulation(symbolMapping(bits(1 : nPilotOFDMsymbols*(nFFT-1)*log2(M)), M, modScheme), nFFT, nPilotOFDMsymbols, nCP, osf);
    sData   = ofdmModulation(symbolMapping(bits(1 : nDataOFDMsymbols*(nFFT-1)*log2(M)), M, modScheme), nFFT, nDataOFDMsymbols, nCP, osf);

    name = sprintf("ofdm_%d%s_N%d_CP%d", M, modScheme, nFFT, nCP);
    if osf ~= 3, name = name + "_osf" + osf; end
    writeFrame(sHeader, [sPilot; sData], name, osf * B);
end

% Single carrier 16-PSK, as in transmitterSC.m
M = 16; Rs = 12.5e6; sps = 75e6 / Rs;
sHeader = pulseShaping(symbolMapping(bitsHeader, 2, "psk"), sps);
sPilot  = pulseShaping(symbolMapping(bits(1 : 60*log2(M)), M, "psk"), sps);
sData   = pulseShaping(symbolMapping(bits(1 : 300*log2(M)), M, "psk"), sps);
writeFrame(sHeader, [sPilot; sData], "sc_16psk_12.5SR", 75e6);

function writeFrame(sHeader, sFrame, name, Fs)
    sFrame = sFrame / max(max(real(sFrame)), max(imag(sFrame)));
    sFrame = [sHeader / max(real(sHeader)); sFrame];
    waveformFormatConversion(sFrame, "waveforms/" + name);
    fprintf("%-26s SG clock %3g MHz  %5.2f us\n", name, Fs / 1e6, numel(sFrame) / Fs * 1e6);
end
