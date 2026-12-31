// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <limits>
#include <map>
#include <set>
#include <string>
#include <vector>

class Node {
public:
	Node() : start(0), end(0) {}
	Node(const int32_t& start, const int32_t& end) : start(start), end(end) {}

	int32_t edge_length(const int32_t& text_index) {
		return std::min(end, text_index + 1) - start;
	}

	int32_t start, end, parent_link = 0, leaf_index = 0;
	std::map<char, int32_t> children{ };
};

class SuffixTree {
public:
	SuffixTree(const std::string& word) {
		text = word + '\u0004'; // Terminal character

		nodes.resize(2 * text.length());
		root = new_node(UNDEFINED, UNDEFINED);
		active_node = root;

		for ( const char& character : text ) {
			extend_suffix_tree(character);
		}
	}

	std::map<std::string, std::set<int32_t>> get_longest_repeated_substrings() {
		const std::vector<int32_t> indexes = do_traversal();
		const std::string word = text.substr(0, text.length() - 1);
		std::map<std::string, std::set<int32_t>> result{ };

		if ( indexes.front() > 0 ) {
			for ( uint32_t i = 1; i < indexes.size(); ++i ) {
				std::string substring = word.substr(indexes[i], indexes.front());
				result[substring].insert(indexes[i]);
			}
		}

		return result;
	}

private:
	void extend_suffix_tree(const char& character) {
		need_parent_link = UNDEFINED;
		remainder++;

		 while ( remainder > 0 ) {
			if ( active_length == 0 ) {
				active_edge = text_index;
			}

			if ( ! nodes[active_node].children.contains(text[active_edge]) ) {
				const int32_t leaf = new_node(text_index, LEAF_NODE);
				nodes[active_node].children[text[active_edge]] = leaf;
				add_suffix_link(active_node);
			} else {
				const int32_t next = nodes[active_node].children[text[active_edge]];
				if ( walk_down(next) ) {
					continue;
				}

				if ( text[nodes[next].start + active_length] == character ) {
					active_length++;
					add_suffix_link(active_node);
					break;
				}

				const uint32_t split = new_node(nodes[next].start, nodes[next].start + active_length);
				nodes[active_node].children[text[active_edge]] = split;
				const int32_t leaf = new_node(text_index, LEAF_NODE);
				nodes[split].children[character] = leaf;
				nodes[next].start += active_length;
				nodes[split].children[text[nodes[next].start]] = next;
				add_suffix_link(split);
			}

			remainder--;

			if ( active_node == root && active_length > 0 ) {
				active_length--;
				active_edge = text_index - remainder + 1;
			} else {
				active_node = ( nodes[active_node].parent_link > 0 ) ? nodes[active_node].parent_link : root;
			}
		}

		text_index++;
	}

	bool walk_down(const int32_t& node) {
		if ( active_length >= nodes[node].edge_length(text_index) ) {
			active_edge += nodes[node].edge_length(text_index);
			active_length -= nodes[node].edge_length(text_index);
			active_node = node;

			return true;
		}

		return false;
	}

	void add_suffix_link(const int32_t& node) {
		if ( need_parent_link != UNDEFINED ) {
			nodes[need_parent_link].parent_link = node;
		}

		need_parent_link = node;
	}

	uint32_t new_node(const int32_t& start, const int32_t& end) {
		Node node(start, end);
		node.leaf_index = ( end == LEAF_NODE ) ? leaf_index_generator++ : UNDEFINED;
		nodes[current_node] = node;

		return current_node++;
	}

	std::vector<int32_t> do_traversal() {
		std::vector<int32_t> indexes{ };
		indexes.emplace_back(UNDEFINED);

		return traversal(indexes, nodes[root], 0);
	}

	std::vector<int32_t> traversal(std::vector<int32_t>& indexes, Node node, const int32_t& height) {
		if ( node.leaf_index == UNDEFINED ) {
			for ( std::pair<char, int32_t> entry : node.children ) {
				Node child = nodes[entry.second];
				traversal(indexes, child, height + child.edge_length(text_index));
			}
		} else if ( indexes.front() < height - node.edge_length(text_index) ) {
			indexes.clear();
			indexes.emplace_back(height - node.edge_length(text_index));
			indexes.emplace_back(node.leaf_index);
		} else if ( indexes.front() == height - node.edge_length(text_index) ) {
			indexes.emplace_back(node.leaf_index);
		}

		return indexes;
	}

	std::vector<Node> nodes;
	std::string text;
	int32_t root;
	int32_t active_node, active_length = 0, active_edge = 0;
	int32_t text_index = 0, current_node = 0, need_parent_link = 0, remainder = 0, leaf_index_generator = 0;

	const int32_t UNDEFINED = -1;
	const int32_t LEAF_NODE = INT32_MAX;
};

// Prints the first (smallest) of the longest repeated substrings, as the label's line.
static void report(const std::string& label, SuffixTree& tree) {
	std::map<std::string, std::set<int32_t>> substrings = tree.get_longest_repeated_substrings();
	std::cout << "  " << label << " is: ";
	if ( substrings.empty() ) {
		std::cout << "No repeated substring";
	} else {
		std::cout << substrings.begin()->first;
	}
	std::cout << std::endl;
}

int main() {
	const std::vector<std::string> tests = {
		"GEEKSFORGEEKS",
		"AAAAAAAAAA",
		"ABCDEFG",
		"ABABABA",
		"ATCGATCGA",
		"banana",
		"abcpqrabpqpq",
		"pqrpqpqabab"
	};
	std::cout << "Longest Repeated Substring in:\n" << std::endl;
	for ( const std::string& test : tests ) {
		SuffixTree tree(test);
		report(test + "$", tree);
	}
	std::cout << std::endl;

	const std::vector<int32_t> limits = { 1'000, 10'000, 100'000 };

	std::ifstream stream("rsc/piDigits.txt");
	const std::string contents( ( std::istreambuf_iterator<char>(stream) ),
						        ( std::istreambuf_iterator<char>() ) );

	for ( const int32_t& limit : limits ) {
		const std::string pi_digits = contents.substr(0, limit);

		const auto begin = std::chrono::high_resolution_clock::now();
		SuffixTree tree(pi_digits);
		report("first " + std::to_string(limit) + " d.p. of Pi", tree);
		const auto end = std::chrono::high_resolution_clock::now();
		const auto elapsed = std::chrono::duration_cast<std::chrono::milliseconds>( end - begin );

		std::cerr << "  (this took " << elapsed.count() << "ms)" << std::endl;
	}

	std::cout << "\nTimings are written to stderr." << std::endl;
}
