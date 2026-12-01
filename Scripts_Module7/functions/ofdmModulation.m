function sOFDM = ofdmModulation(symbols, nFFT, nOFDMsymbols, nCP, osf)
    %OFDMMODULATION Performs OFDM modulation on the input symbols.
    %
    % Input:
    %   symbols         Complex-valued symbols.
    %   nFFT            Number of subcarriers (FFT length).
    %   nOFDMsymbols    Number of OFDM symbols.
    %   nCP             Cyclic prefix length.
    %   osf             Oversampling factor.
    %
    % Output:
    %   sOFDM           Complex baseband OFDM signal.

    nFFTosf = nFFT * osf;
    nCPosf = nCP * osf;

    % Serial-to-Parallel Converter (S/P).
    %A5%%%%%
    ofdmGridFreq = reshape(symbols, nFFT - 1, nOFDMsymbols);
    %A5%%%%%

    % Allocate null at the DC subcarrier.
    %A6%%%%%
    ofdmGridFreqDCNull = [ofdmGridFreq(1 : nFFT/2, :); zeros(1, nOFDMsymbols); ofdmGridFreq(nFFT/2 + 1 : end, :)];
    %A6%%%%%

    % Oversampling is achieved by padding the null subcarriers.
    ofdmGridFreqOversampled = zeros(nFFTosf, nOFDMsymbols);
    %A7%%%%%
    ofdmGridFreqOversampled(nFFTosf/2 + 1 + (-nFFT/2 : nFFT/2 - 1), :) = ofdmGridFreqDCNull;
    %A7%%%%%

    % Perform IFFT.
    X = ifftshift(ofdmGridFreqOversampled, 1);
    %A8%%%%%
    ofdmGridTime = ifft(X, [], 1);
    %A8%%%%%

    % Append cyclic prefix.
    %A9%%%%%
    ofdmGridTimeCP = [ofdmGridTime(end - nCPosf + 1 : end, :); ofdmGridTime];
    %A9%%%%%

    % Parallel-to-Serial Converter (P/S).
    %A10%%%%%
    sOFDM = ofdmGridTimeCP(:);
    %A10%%%%%
end
