# include/dsa/ — public headers

**What goes here:** one header per structure or module: `alloc.h`, `slice.h`, `vec.h`, `arena.h`, `list.h`, `ring.h`, `pool.h`, `sort.h`, `search.h`, `map.h`, `heap.h`, `rbtree.h`, `btree.h`, `graph.h`, … Users include them as `#include <dsa/vec.h>` (`-Iinclude`).

**Filled by:** L0 onwards, one header per build row. `alloc.h` (the `dsa_allocator` interface) and `counters.h` (cost counters) come first, in L0: the harness's counting and failing allocators (row H) implement it. Empty now.

**Spec:** hub `docs/dsa/library.md` § API conventions (summarised in the root README).

**Rules:**
- **Include guard:** `include/dsa/<name>.h` uses `DSA_<NAME>_H` (e.g. `DSA_VEC_H` for `vec.h`).
- **Self-contained:** each header compiles on its own. `make header-check` (part of `make build`) checks this and the guard name, once plain and once with `-DDSA_COUNTERS`.
- Public names start with `dsa_` (types, status codes) or the structure's name (`vec_push`).
- Each mutating function's comment states its guarantee on allocation failure (strong or basic) and what invalidates iterators.
- Entry points take `const dsa_allocator *`. Nothing calls `malloc` except the default allocator.
- **Before writing each header,** write one line per convention it follows in its topic note: why, and the alternative you rejected. If you disagree with a convention, add it to the hub retro inbox (`progress/retro-inbox.md`).

**Own work:** every header here is yours, without AI authoring.