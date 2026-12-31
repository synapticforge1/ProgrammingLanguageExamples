# Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# This is the page's own fft function, not its FFTW call (a package); the output is the magnitude of each value, like main_py.py.
using Printf

function fft(a)
    y1 = Any[]; y2 = Any[]
    n = length(a)
    if n ==1 return a end
    wn(n) = exp(-2*π*im/n)
    y_even = fft(a[1:2:end])
    y_odd = fft(a[2:2:end])
    w = 1
    for k in 1:Int(n/2)
        push!(y1, y_even[k] + w*y_odd[k])
        push!(y2, y_even[k] - w*y_odd[k])
        w = w*wn(n)
    end
    return vcat(y1,y2)
end

println(join([@sprintf("%.3f", abs(c)) for c in fft([1,1,1,1,0,0,0,0])], " "))
