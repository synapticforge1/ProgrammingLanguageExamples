use std::ptr;

fn main(){
    const P: *const i32 = ptr::null();
    assert!(P.is_null());}