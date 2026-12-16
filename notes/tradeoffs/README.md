# notes/tradeoffs/ — trade-off studies

**What goes here:** `T1.md`, `T2.md`, `T3.md`. Each study takes two or three units: write 4–6 realistic workloads; predict which built structure wins each one and why; measure the candidates with the same harness and standards (`bench/`); explain the gaps and find one production system that made the same choice. Each study adds lines to `DECISIONS.md`.

| Study | After | Scope |
|---|---|---|
| T1 — sequences and buffers | L1 | Slice, dynamic array, linked lists, ring buffer; arena vs pool vs `malloc`; one field scanned in array-of-structs vs struct-of-arrays vs array-of-pointers |
| T2 — maps and ordered data | L4 | Linear array of pairs (crossover n vs the hash table), chaining vs control-byte hash table, sorted array + binary search, red-black tree, B-tree; heap vs sorted insertion; dedup/join of two lists |
| T3 — specialised structures | L6 | Prefix workload: sorted array + `lower_bound` vs hash map vs trie (if built); LRU and Bloom filter vs a plain cache or set |

Empty now. **Own work:** every study is yours.
