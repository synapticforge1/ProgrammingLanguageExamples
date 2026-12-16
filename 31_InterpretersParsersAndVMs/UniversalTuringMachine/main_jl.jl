# Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Base.show

@enum Move Left=1 Stay Right

mutable struct MachineState
    state::String
    tape::Dict{Int, String}
    headpos::Int
end

struct Rule
    instate::String
    s1::String
    s2::String
    move::Move
    outstate::String
end

struct Program
    title::String
    initial::String
    final::String
    blank::String
    rules::Vector{Rule}
end

const testprograms = [
    (Program("incr machine", "q0", "qf", "B",
        [Rule("q0", "1", "1", Right, "q0"), Rule("q0", "B", "1", Stay, "qf")]),
     Dict(1 =>"1", 2 => "1", 3 => "1")),
    (Program("busy beaver", "a", "halt", "0",
        [Rule("a", "0", "1", Right, "b"), Rule("a", "1", "1", Left, "c"),
         Rule("b", "0", "1", Left, "a"), Rule("b", "1", "1", Right, "b"),
         Rule("c", "0", "1", Left, "b"), Rule("c", "1", "1", Stay, "halt")]),
     Dict()),
    (Program("sorting test", "A", "STOP", "0",
        [Rule("A", "1", "1", Right, "A"), Rule("A", "2", "3", Right, "B"), Rule("A", "0", "0", Left, "E"),
         Rule("B", "1", "1", Right, "B"), Rule("B", "2", "2", Right, "B"), Rule("B", "0", "0", Left, "C"),
         Rule("C", "1", "2", Left, "D"), Rule("C", "2", "2", Left, "C"), Rule("C", "3", "2", Left, "E"),
         Rule("D", "1", "1", Left, "D"), Rule("D", "2", "2", Left, "D"), Rule("D", "3", "1", Right, "A"),
         Rule("E", "1", "1", Left, "E"), Rule("E", "0", "0", Right, "STOP")]),
     Dict(i => string(c) for (i, c) in enumerate("22212212121212")))]

function show(io::IO, mstate::MachineState)
    ibracket(i, curpos, val) = (i == curpos) ? "[$val] " : "$val "
    print(io, "$(mstate.state) \t ")
    for i in sort(collect(keys(mstate.tape)))
        print(io, ibracket(i, mstate.headpos, mstate.tape[i]))
    end
end

function turing(program, tape)
    println("$(program.title)\n")
    mstate = MachineState(program.initial, tape, 1)
    while true
        if !haskey(mstate.tape, mstate.headpos)
            mstate.tape[mstate.headpos] = program.blank
        end
        println(mstate)
        if mstate.state == program.final
            break
        end
        for rule in program.rules
            if rule.instate == mstate.state && rule.s1 == mstate.tape[mstate.headpos]
                mstate.tape[mstate.headpos] = rule.s2
                if rule.move == Left
                    mstate.headpos -= 1
                elseif rule.move == Right
                    mstate.headpos += 1
                end
                mstate.state = rule.outstate
                break
            end
        end
    end
end

for (i, (prog, tape)) in enumerate(testprograms)
    i > 1 && println()
    turing(prog, tape)
end
