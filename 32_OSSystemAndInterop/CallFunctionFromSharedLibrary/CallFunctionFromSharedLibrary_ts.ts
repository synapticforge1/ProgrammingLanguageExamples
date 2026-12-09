#! deno run
import { dlopen, dlsym, define, call } from 'npm:ffi-napi';

const lib = dlopen('add.so'); // Load library
const add = define('add', dlsym(lib, 'add'), ['int32', 'int32'], 'int32'); // Define the function

console.log(call(add, [1, 2]));