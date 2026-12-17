# Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
# Based on the Rosetta Code Julia solution (GFDL 1.3), with the size added. See ATTRIBUTION.md.
""" A mutable struct representing a nine-pin serial port with labeled pins. """
mutable struct NinePinSerialPort
    pins::Vector{Bool}
    function NinePinSerialPort()
        this = new()
        this.pins = falses(9)
        return this
    end
end

# Labels for the nine pins of the serial port.
const NINE_PIN_LABELS = ["CD", "RD", "TD", "", "SG", "DSR", "RTS", "CTS"]

""" Show a labeled representation of the pins of the nine-pin serial port. """
function Base.show(io::IO, port::NinePinSerialPort)
    for i in [1:3; 5:8]
        print(io, "$(NINE_PIN_LABELS[i]): $(port.pins[i])\n")
    end
end

""" Get the state of a specific pin of the nine-pin serial port. """
function Base.getindex(port::NinePinSerialPort, pin::Int)
    return port.pins[pin]
end
""" Set the state of a specific pin of the nine-pin serial port. """
function Base.setindex!(port::NinePinSerialPort, value::Bool, pin::Int)
    port.pins[pin] = value
end

const CD = 1
const RD = 2
const TD = 3
const SG = 5
const DSR = 6
const RTS = 7
const CTS = 8

# test it
port = NinePinSerialPort()
println("The port begins at defaults, which are:\n$port")  
port[CTS] = true
println("CD pin of port, which is pin $CD, is now $(port[CD])")
println("CTS pin of port, which is pin $CTS, is now $(port[CTS])")
println("\nThe port is now:\n$port")
println("size: $(sizeof(port.pins)) bytes (sizeof of the Vector{Bool} of pins, one byte per pin)")
