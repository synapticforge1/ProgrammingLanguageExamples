// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D17): the file was a placeholder (a delta_bearing program); replaced with the Rosetta Code Stack solution.
type Link<T> = Option<Box<Frame<T>>>;

pub struct Stack<T> {
    head: Link<T>,
}
struct Frame<T> {
    elem: T,
    next: Link<T>,
}

impl<T> Stack<T> {
    /// Return new, empty stack
    pub fn new() -> Self {
        Stack { head: None }
    }

    /// Add element to top of the stack
    pub fn push(&mut self, elem: T) {
        let new_frame = Box::new(Frame {
            elem: elem,
            next: self.head.take(),
        });
        self.head = Some(new_frame);
    }

    /// Remove element from top of stack, returning the value
    pub fn pop(&mut self) -> Option<T> {
        self.head.take().map(|frame| {
            let frame = *frame;
            self.head = frame.next;
            frame.elem
        })
    }

    /// Get immutable reference to top element of the stack
    pub fn peek(&self) -> Option<&T> {
        self.head.as_ref().map(|frame| &frame.elem)
    }

    /// True when the stack holds no elements
    pub fn is_empty(&self) -> bool {
        self.head.is_none()
    }
}

// The Drop trait tells the compiler how to free an object after it goes out of scope.
// By default, the compiler would do this recursively which *could* blow the stack for
// extraordinarily long lists. This simply tells it to do it iteratively.
impl<T> Drop for Stack<T> {
    fn drop(&mut self) {
        let mut cur_link = self.head.take();
        while let Some(mut boxed_frame) = cur_link {
            cur_link = boxed_frame.next.take();
        }
    }
}

fn main() {
    let mut stack = Stack::new();
    println!("empty: {}", stack.is_empty());
    for i in 1..=3 {
        stack.push(i);
        println!("push {}", i);
    }
    println!("empty: {}", stack.is_empty());
    while let Some(v) = stack.pop() {
        println!("pop {}", v);
    }
    println!("empty: {}", stack.is_empty());
}
