---
name: odin-programming
description: >
   MUST USE WHEN: 1. editing `.odin` files; 2. invoking the `odin` program
   3. discussing the odin programming language
license: MIT
allowed-tools: Bash read edit write
---

# Overview
Odin is a C-like language with manual memory management.
It resembles a simplified C with Go-like ergonomics:
- packages are directories of Odin files
- `defer` keyword for cleanup
- explicit error handling (if checks, no exceptions)

**NOTE: functions are called *procedures* in Odin and are defined as `NAME :: proc (...) { ... }`, for example `add :: proc (a: int, b: int) { return a + b}`*

To write Odin, you write code as if you were writing C in a Go-like way.


# `odin` commands
**Odin's CLI is brittle, use these EXACT commands**

* Syntax Check: File
   * `odin check <filepath> -file`
* Syntax Check: Package (dir)
   * `odin check <package dir>`
* Build file
   * `odin check <filepath> -file`
* Build package (dir)
   * `odin build <package dir>`
* Execute program (file)
   * `odin run <filepath> -file`
* Execute program (package)
   * `odin run <package dir>`


# Workflow

1. Write initial solution using known syntax only
2. Don't guess at the API — use provided tools to determine
   definitions in the standard library.

   1. odin_list_packages  ->  list packages
   2. odin_package_decls  ->  compact declaration list
   3. odin_ident_docs     ->  detail for one declaration
   4. odin_apropos        ->  search declaration names

3. Validate with compiler:
   * Validate syntax / build program
   * Execute program

4. IF errors
   - read compiler output
   - correct code
   - repeat loop
5. **Only output final code to user after succesful compilation or if you are truly stuck**

# Odin
## Hello, world

```odin
package main
import "core:fmt"

main :: proc() {
   fmt.println("hello!")
}
```

## Packages
- Odin is package-based, not file-based
- A directory with `.odin` files is called a package
- Every file begins with `package <name>`
- All `.odin` files in a directory (package) MUST use the same package name
- Execution starts from `main :: proc()` procedure

## Import rules
- `import "<collection>:<package relpath>"`
  - e.g. `"core:mem/virtual"` selects the `virtual` package nested inside the `mem` package in the `core` collection
- package nesting has no semantic meaning, it is just a means of organizing code
- imports can be aliased: `import rl "vendor:raylib"`
- all package definitions are public UNLESS you use `@(private) <definition>`
- Main collections are `base`, `core` (~stdlib) and `vendor` (vendored libraries like raylib)

## Syntax
```odin
// comment
x := 10
x: i32 = 10
CONSTANT_VAL :: 10

// TODO: data-types

Person :: struct {
    name: string,
    age: int,
}
pers := Person{"john", 30}
fmt.println("name: %s", pers.name)

//Pointers
person_ptr := &p // addres-of
// p^ -- deref p

// 'functions' are called procedures
add :: proc(a: int, b: int) -> int {
    return a + b
}

if x > 10 {

} else if x > 5 {

} else {

}

// 3 equivalent for-loops
for i := 0; i < 10; i += 1 {
    foo();
}
for i := 0; i < 10; i += do foo()
for i in 0..<10 do foo() // [0;10[  '0..=10' for the closed interval

// Iteration (over string, slice, array, map, ..)
for ch in "hello" {}
for val in [3]int{1, 2, 3} {} // array
for val in []int{1, 2, 3} {} // slice

// create a map. iterate over it;
some_map := make(map[string]int) // implied make(..., context.allocator)
defer delete(some_map)
m["A"] = 1
m["C"] = 2

for key in some_map {}

// Dynamic array -- basically a slice BUT their lengths may change @ runtime
x: [dynamic]int
defer delete(x)
append(&x, 1) // [1]
inject_at(&x, 0, 10) // [10, 1]
assign_at(&x, 1, 2) // [10, 2]

// NOTE, a second index (int) value can be added:
for ch, ndx in "hello" {}
```

## Allocators
- You must manage memory manually in Odin.
- Allocations are handled by allocators
- Two main allocators
  - `context.allocator`
  - `context.temp_allocator`

**YOU** must call `free_all(context.temp_allocator)` occasionally. This could be at end of every game loop or similar. Use as a scratch buffer.

Like Zig, you could also make types which maintain their own allocators:
```odin
import "base:runtime"
import "core:mem/virtual"

Foo :: struct {
   arena_perm: virtual.Arena
   arena_temp: virtual.Arena

   alloc_perm: runtime.Allocator
   alloc_temp: runtime.Allocator
   // ...
}

main :: proc() {
   foo: Foo
   foo.allocator_permanent = virtual.arena_allocator(&foo.arena_perm)
   foo.allocator_temp = virtual.arena_allocator(&foo.arena_temp)
}
```

### Tracking memory leaks
You can use the tracking allocator to get warnings if your program is leaking memory.

Below showcases how to:
- only use a tracking allocator when compiling with `-debug` (using `when ODIN_DEBUG`)
- check at program end for leaks (in `defer` block)

```odin
import "core:mem"
import "core:fmt"

main :: proc() {
   when ODIN_DEBUG {
      track: mem.Tracking_Allocator
      mem.tracking_allocator_init(&track, context.allocator)
      context.allocator = mem.tracking_allocator(&track)

      defer {
         if len(track.allocation_map) > 0 {
            fmt.eprintf("=== %v Allocations leaking! ===\n", len(track.allocation_map))
            for _, entry in track.allocation_map {
               fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
            }
         }
         mem.tracking_allocator_destroy(&track)
      }
   }
}
```
(Note: this is a wrapper around an existing allocator)


## Context
Each scope has an implicit value named `context`.
```odin
main :: proc() {
   c := context // copy current scope's context

   context.foo = 100
   {
      // context is local to each scope, changes here will carry to
      // called procedures etc, but won't affect enclosing scopes
      context.foo = 200
      assert(context.foo == 200)

      // can override the allocator for this scope (and descendants)
      context.allocator = my_custom_allocator()
   }
   assert(context.foo == 100)
}
```

