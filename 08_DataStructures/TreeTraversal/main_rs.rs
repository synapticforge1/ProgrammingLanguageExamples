// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated for current Rust (no box_syntax or box_patterns) and the shared test data. See ATTRIBUTION.md.
// Changed (D17): the file was a placeholder (a delta_bearing program); replaced with the Rosetta Code Tree traversal solution.
use std::collections::VecDeque;

#[derive(Debug)]
struct TreeNode<T> {
    value: T,
    left: Option<Box<TreeNode<T>>>,
    right: Option<Box<TreeNode<T>>>,
}

enum TraversalMethod {
    PreOrder,
    InOrder,
    PostOrder,
    LevelOrder,
    ReversePreOrder,
    BottomUpOrder,
}

impl<T> TreeNode<T> {
    pub fn new(arr: &[[i8; 3]]) -> TreeNode<i8> {
        let l = match arr[0][1] {
            -1 => None,
            i => Some(Box::new(TreeNode::<i8>::new(&arr[(i - arr[0][0]) as usize..]))),
        };
        let r = match arr[0][2] {
            -1 => None,
            i => Some(Box::new(TreeNode::<i8>::new(&arr[(i - arr[0][0]) as usize..]))),
        };

        TreeNode {
            value: arr[0][0],
            left: l,
            right: r,
        }
    }

    pub fn traverse(&self, tr: &TraversalMethod) -> Vec<&TreeNode<T>> {
        match tr {
            TraversalMethod::PreOrder => self.iterative_preorder(),
            TraversalMethod::InOrder => self.iterative_inorder(),
            TraversalMethod::PostOrder => self.iterative_postorder(),
            TraversalMethod::LevelOrder => self.iterative_levelorder(),
            // right, left, node is the preorder sequence read backwards
            TraversalMethod::ReversePreOrder => {
                let mut v = self.iterative_preorder();
                v.reverse();
                v
            }
            // the level order sequence read backwards
            TraversalMethod::BottomUpOrder => {
                let mut v = self.iterative_levelorder();
                v.reverse();
                v
            }
        }
    }

    fn iterative_preorder(&self) -> Vec<&TreeNode<T>> {
        let mut stack: Vec<&TreeNode<T>> = Vec::new();
        let mut res: Vec<&TreeNode<T>> = Vec::new();

        stack.push(self);
        while !stack.is_empty() {
            let node = stack.pop().unwrap();
            res.push(node);
            if let Some(n) = node.right.as_deref() {
                stack.push(n);
            }
            if let Some(n) = node.left.as_deref() {
                stack.push(n);
            }
        }
        res
    }

    // From left to right
    fn iterative_inorder(&self) -> Vec<&TreeNode<T>> {
        let mut stack: Vec<&TreeNode<T>> = Vec::new();
        let mut res: Vec<&TreeNode<T>> = Vec::new();
        let mut opt = Some(self);

        while {
            // Descend leftwards
            while let Some(tree) = opt {
                stack.push(tree);
                opt = tree.left.as_deref();
            }
            !stack.is_empty()
        } {
            let tree = stack.pop().unwrap();
            res.push(tree);
            opt = tree.right.as_deref();
        }
        res
    }

    // Left-to-right postorder is same sequence as right-to-left preorder, reversed
    fn iterative_postorder(&self) -> Vec<&TreeNode<T>> {
        let mut stack: Vec<&TreeNode<T>> = Vec::new();
        let mut res: Vec<&TreeNode<T>> = Vec::new();

        stack.push(self);
        while !stack.is_empty() {
            let node = stack.pop().unwrap();
            res.push(node);
            if let Some(n) = node.left.as_deref() {
                stack.push(n);
            }
            if let Some(n) = node.right.as_deref() {
                stack.push(n);
            }
        }
        res.reverse();
        res
    }

    fn iterative_levelorder(&self) -> Vec<&TreeNode<T>> {
        let mut queue: VecDeque<&TreeNode<T>> = VecDeque::new();
        let mut res: Vec<&TreeNode<T>> = Vec::new();

        queue.push_back(self);
        while !queue.is_empty() {
            let node = queue.pop_front().unwrap();
            res.push(node);
            if let Some(n) = node.left.as_deref() {
                queue.push_back(n);
            }
            if let Some(n) = node.right.as_deref() {
                queue.push_back(n);
            }
        }
        res
    }
}

fn show(label: &str, root: &TreeNode<i8>, method: TraversalMethod) {
    print!("{}", label);
    for n in root.traverse(&method) {
        print!(" {}", n.value);
    }
    println!();
}

fn main() {
    // Array representation of task tree: [value, left value, right value], -1 for no child
    let arr_tree = [[1, 2, 3],
                    [2, 4, 5],
                    [3, 6, -1],
                    [4, 7, -1],
                    [5, -1, -1],
                    [6, 8, 9],
                    [7, -1, -1],
                    [8, -1, -1],
                    [9, -1, -1]];

    let root = TreeNode::<i8>::new(&arr_tree);

    show("  preorder:", &root, TraversalMethod::PreOrder);
    show("   inorder:", &root, TraversalMethod::InOrder);
    show(" postorder:", &root, TraversalMethod::PostOrder);
    show("levelorder:", &root, TraversalMethod::LevelOrder);
    println!();
    println!("The generalisation of function dfs allows:");
    show("    reverse_preorder:", &root, TraversalMethod::ReversePreOrder);
    println!("The generalisation of function ls allows:");
    show("     bottom_up_order:", &root, TraversalMethod::BottomUpOrder);
}
