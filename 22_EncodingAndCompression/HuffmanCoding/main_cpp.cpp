// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
#include <iostream>
#include <queue>
#include <map>
#include <vector>
#include <climits> // for CHAR_BIT
#include <iterator>
#include <algorithm>

const int UniqueSymbols = 1 << CHAR_BIT;
const char* SampleString = "this is an example for huffman encoding";

typedef std::vector<bool> HuffCode;
typedef std::map<char, HuffCode> HuffCodeMap;

class INode
{
public:
    const int f;
    const char key; // first symbol of the subtree: the tie-break

    virtual ~INode() {}

protected:
    INode(int f, char key) : f(f), key(key) {}
};

class InternalNode : public INode
{
public:
    INode *const left;
    INode *const right;

    InternalNode(INode* c0, INode* c1) : INode(c0->f + c1->f, c0->key), left(c0), right(c1) {}
    ~InternalNode()
    {
        delete left;
        delete right;
    }
};

class LeafNode : public INode
{
public:
    const char c;

    LeafNode(int f, char c) : INode(f, c), c(c) {}
};

struct NodeCmp
{
    bool operator()(const INode* lhs, const INode* rhs) const
    {
        return lhs->f != rhs->f ? lhs->f > rhs->f : lhs->key > rhs->key;
    }
};

INode* BuildTree(const int (&frequencies)[UniqueSymbols])
{
    std::priority_queue<INode*, std::vector<INode*>, NodeCmp> trees;

    for (int i = 0; i < UniqueSymbols; ++i)
    {
        if(frequencies[i] != 0)
            trees.push(new LeafNode(frequencies[i], (char)i));
    }
    while (trees.size() > 1)
    {
        INode* childL = trees.top();
        trees.pop();

        INode* childR = trees.top();
        trees.pop();

        INode* parent = new InternalNode(childL, childR);
        trees.push(parent);
    }
    return trees.top();
}

void GenerateCodes(const INode* node, const HuffCode& prefix, HuffCodeMap& outCodes)
{
    if (const LeafNode* lf = dynamic_cast<const LeafNode*>(node))
    {
        outCodes[lf->c] = prefix;
    }
    else if (const InternalNode* in = dynamic_cast<const InternalNode*>(node))
    {
        HuffCode leftPrefix = prefix;
        leftPrefix.push_back(false);
        GenerateCodes(in->left, leftPrefix, outCodes);

        HuffCode rightPrefix = prefix;
        rightPrefix.push_back(true);
        GenerateCodes(in->right, rightPrefix, outCodes);
    }
}

int main()
{
    // Build frequency table
    int frequencies[UniqueSymbols] = {0};
    const char* ptr = SampleString;
    while (*ptr != '\0')
        ++frequencies[(unsigned char)*ptr++];

    INode* root = BuildTree(frequencies);
    
    HuffCodeMap codes;
    GenerateCodes(root, HuffCode(), codes);
    delete root;

    // Shortest code first, then by symbol
    std::vector<HuffCodeMap::const_iterator> order;
    for (HuffCodeMap::const_iterator it = codes.begin(); it != codes.end(); ++it)
        order.push_back(it);
    std::stable_sort(order.begin(), order.end(),
                     [](HuffCodeMap::const_iterator a, HuffCodeMap::const_iterator b)
                     { return a->second.size() < b->second.size(); });

    std::cout << "Symbol\tWeight\tHuffman Code" << std::endl;
    for (size_t i = 0; i < order.size(); ++i)
    {
        HuffCodeMap::const_iterator it = order[i];
        std::cout << it->first << "\t\t" << frequencies[(unsigned char)it->first] << "\t\t";
        std::copy(it->second.begin(), it->second.end(),
                  std::ostream_iterator<bool>(std::cout));
        std::cout << std::endl;
    }
    return 0;
}
