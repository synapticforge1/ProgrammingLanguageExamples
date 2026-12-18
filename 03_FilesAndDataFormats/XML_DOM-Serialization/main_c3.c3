// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3's standard library has no XML module, so a small hand-written DOM and serializer are used.
module rosettacode;

import std::io;

// A minimal DOM: an element has a name, text and child elements.
struct Node
{
	String name;
	String text;
	Node*[8] children;
	int count;
}

fn void Node.add_child(Node* self, Node* child)
{
	self.children[self.count] = child;
	self.count++;
}

// Pretty-print like Python's minidom: text-only elements stay on one line.
fn void serialize(Node* n, int depth)
{
	for (int i = 0; i < 4 * depth; i++) io::print(" ");
	if (n.count == 0)
	{
		io::printfn("<%s>%s</%s>", n.name, n.text, n.name);
		return;
	}
	io::printfn("<%s>", n.name);
	for (int i = 0; i < n.count; i++) serialize(n.children[i], depth + 1);
	for (int i = 0; i < 4 * depth; i++) io::print(" ");
	io::printfn("</%s>", n.name);
}

fn int main(String[] args)
{
	Node root = { .name = "root", .text = "" };
	Node element = { .name = "element", .text = "Some text here" };
	root.add_child(&element);

	io::printn(`<?xml version="1.0" ?>`);
	serialize(&root, 0);
	return 0;
}
