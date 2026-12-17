# Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), which handles a failed call with try/catch; here the catch handles the MethodError of an unknown method. See ATTRIBUTION.md.
# Julia has no method-missing hook: a call to an undefined method raises MethodError, and the program responds to it.
struct Example end
foo(::Example) = println("this is foo")
bar(::Example) = println("this is bar")

function send(obj, name::Symbol, args...)
    try
        getfield(Main, name)(obj, args...)
    catch e
        if e isa UndefVarError || e isa MethodError
            println("tried to handle unknown method ", name)
            if !isempty(args)
                println("it had arguments: ('", join(args, "', '"), "'", length(args) == 1 ? "," : "", ")")
            end
        else
            rethrow()
        end
    end
end

example = Example()
send(example, :foo)
send(example, :bar)
send(example, :grill)
send(example, :ding, "dong")
