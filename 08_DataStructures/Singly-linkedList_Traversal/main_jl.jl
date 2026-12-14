# Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
abstract type AbstractNode{T} end

struct EmptyNode{T} <: AbstractNode{T} end
mutable struct Node{T} <: AbstractNode{T}
    data::T
    next::AbstractNode{T}
end
Node{T}(x) where T = Node{T}(x::T, EmptyNode{T}())

mutable struct LinkedList{T}
    head::AbstractNode{T}
end
LinkedList{T}() where T = LinkedList{T}(EmptyNode{T}())
LinkedList() = LinkedList{Any}()

Base.isempty(ll::LinkedList) = ll.head isa EmptyNode
function lastnode(ll::LinkedList)
    if isempty(ll) throw(BoundsError()) end
    nd = ll.head
    while !(nd.next isa EmptyNode)
        nd = nd.next
    end
    return nd
end

function Base.push!(ll::LinkedList{T}, x::T) where T
    nd = Node{T}(x)
    if isempty(ll)
        ll.head = nd
    else
        tail = lastnode(ll)
        tail.next = nd
    end
    return ll
end

Base.iterate(ll::LinkedList) = iterate(ll, ll.head)
Base.iterate(::LinkedList, st::Node) = st.data, st.next
Base.iterate(::LinkedList, ::EmptyNode) = nothing
Base.eltype(::LinkedList{T}) where {T} = T

lst = LinkedList{String}()
push!(lst, "big")
push!(lst, "fjords")
push!(lst, "vex")
push!(lst, "quick")
push!(lst, "waltz")
push!(lst, "nymph")

parts = String[]
for w in lst
    push!(parts, w)
end
println(join(parts, " -> "))
