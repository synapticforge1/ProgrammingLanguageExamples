// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The tree is built as in the RC solution (nth_element). The search is Moore's table 6.4, as in main_py.py,
// so that the visited-node count is the same in every language (the RC search counts nodes differently).
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <limits>
#include <vector>

/**
 * Class for representing a point. coordinate_type must be a numeric type.
 */
template<typename coordinate_type, size_t dimensions>
class point {
public:
    point(std::array<coordinate_type, dimensions> c) : coords_(c) {}
    point(std::initializer_list<coordinate_type> list) {
        size_t n = std::min(dimensions, list.size());
        std::copy_n(list.begin(), n, coords_.begin());
    }
    coordinate_type get(size_t index) const {
        return coords_[index];
    }
    /** Returns the distance squared from this point to another point. */
    double distance(const point& pt) const {
        double dist = 0;
        for (size_t i = 0; i < dimensions; ++i) {
            double d = get(i) - pt.get(i);
            dist += d * d;
        }
        return dist;
    }
private:
    std::array<coordinate_type, dimensions> coords_;
};

template<typename coordinate_type, size_t dimensions>
void print_point(const char* label, const point<coordinate_type, dimensions>& pt) {
    std::printf("%s[", label);
    for (size_t i = 0; i < dimensions; ++i)
        std::printf(i > 0 ? ", %.6f" : "%.6f", static_cast<double>(pt.get(i)));
    std::printf("]\n");
}

template<typename coordinate_type, size_t dimensions>
class kdtree {
public:
    typedef point<coordinate_type, dimensions> point_type;
    struct result {
        const point_type* nearest;
        double dist_sqd;
        int nodes_visited;
    };
private:
    struct node {
        node(const point_type& pt) : point_(pt), left_(nullptr), right_(nullptr) {}
        point_type point_;
        node* left_;
        node* right_;
    };
    node* root_ = nullptr;
    std::vector<node> nodes_;

    struct node_cmp {
        node_cmp(size_t index) : index_(index) {}
        bool operator()(const node& n1, const node& n2) const {
            return n1.point_.get(index_) < n2.point_.get(index_);
        }
        size_t index_;
    };

    node* make_tree(size_t begin, size_t end, size_t index) {
        if (end <= begin)
            return nullptr;
        size_t n = begin + (end - begin)/2;
        auto i = nodes_.begin();
        std::nth_element(i + begin, i + n, i + end, node_cmp(index));
        index = (index + 1) % dimensions;
        nodes_[n].left_ = make_tree(begin, n, index);
        nodes_[n].right_ = make_tree(n + 1, end, index);
        return &nodes_[n];
    }

    // Moore's table 6.4, with a count of the nodes visited.
    result nn(const node* kd, const point_type& target, size_t s, double max_dist_sqd) const {
        if (kd == nullptr)
            return {nullptr, std::numeric_limits<double>::infinity(), 0};
        int nodes_visited = 1;
        const node* nearer = kd->right_;
        const node* further = kd->left_;
        if (target.get(s) <= kd->point_.get(s)) {
            nearer = kd->left_;
            further = kd->right_;
        }
        size_t s2 = (s + 1) % dimensions;
        result r = nn(nearer, target, s2, max_dist_sqd);
        nodes_visited += r.nodes_visited;
        double m = r.dist_sqd < max_dist_sqd ? r.dist_sqd : max_dist_sqd;
        double d = kd->point_.get(s) - target.get(s);
        d *= d;
        if (d > m) {
            r.nodes_visited = nodes_visited;
            return r;
        }
        d = kd->point_.distance(target);
        if (d < r.dist_sqd) {
            r.nearest = &kd->point_;
            r.dist_sqd = d;
            m = d;
        }
        result t = nn(further, target, s2, m);
        nodes_visited += t.nodes_visited;
        if (t.dist_sqd < r.dist_sqd) {
            r.nearest = t.nearest;
            r.dist_sqd = t.dist_sqd;
        }
        r.nodes_visited = nodes_visited;
        return r;
    }
public:
    kdtree(const kdtree&) = delete;
    kdtree& operator=(const kdtree&) = delete;

    template<typename iterator>
    kdtree(iterator begin, iterator end) : nodes_(begin, end) {
        root_ = make_tree(0, nodes_.size(), 0);
    }

    template<typename func>
    kdtree(func&& f, size_t n) {
        nodes_.reserve(n);
        for (size_t i = 0; i < n; ++i)
            nodes_.push_back(f());
        root_ = make_tree(0, nodes_.size(), 0);
    }

    result nearest(const point_type& pt) const {
        return nn(root_, pt, 0, std::numeric_limits<double>::infinity());
    }
};

template<typename tree_type>
void show_nearest(const char* heading, const tree_type& tree, const typename tree_type::point_type& pt) {
    auto r = tree.nearest(pt);
    std::printf("%s:\n", heading);
    print_point("Point:            ", pt);
    print_point("Nearest neighbor: ", *r.nearest);
    std::printf("Distance:         %.6f\n", std::sqrt(r.dist_sqd));
    std::printf("Nodes visited:    %d\n\n", r.nodes_visited);
}

void test_wikipedia() {
    typedef point<double, 2> point2d;
    typedef kdtree<double, 2> tree2d;

    point2d points[] = { { 2, 3 }, { 5, 4 }, { 9, 6 }, { 4, 7 }, { 8, 1 }, { 7, 2 } };

    tree2d tree(std::begin(points), std::end(points));
    show_nearest("Wikipedia example data", tree, point2d({ 9, 2 }));
}

typedef point<double, 3> point3d;
typedef kdtree<double, 3> tree3d;

// minstd generator (start 1), so every language gets the same points
struct random_point_generator {
    long long state_ = 1;

    double next() {
        state_ = state_ * 48271 % 2147483647;
        return static_cast<double>(state_) / 2147483647.0;
    }

    point3d operator()() {
        double x = next();
        double y = next();
        double z = next();
        return point3d({x, y, z});
    }
};

void test_random(size_t count) {
    random_point_generator rpg;
    tree3d tree(rpg, count);
    point3d pt(rpg());
    show_nearest("k-d tree with 1000 random 3D points", tree, pt);
}

int main() {
    test_wikipedia();
    test_random(1000);
    return 0;
}
