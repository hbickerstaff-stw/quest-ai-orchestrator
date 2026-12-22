---
name: data-structures-efficiency
description: Analyze and improve data structure choices, algorithmic complexity, memory usage, operation efficiency, indexing, caching, batching, and performance tradeoffs in software systems.
---

# Data Structures Efficiency

## Purpose

Choose data structures and operations that fit correctness, scale, latency, and memory requirements.

## Use When

- Reviewing algorithmic complexity or performance-sensitive logic.
- Choosing between arrays, maps, sets, trees, heaps, queues, graphs, indexes, caches, or probabilistic structures.
- Debugging high CPU, memory growth, slow operations, or inefficient repeated work.
- Designing batch processing, streaming, caching, or lookup-heavy workflows.

## Inputs

- Operation mix, data volume, growth expectations, and latency targets
- Current algorithm, data structures, memory profile, and hot paths
- Profiling output, benchmarks, logs, and production symptoms

## Process

1. Identify dominant operations: lookup, insert, delete, scan, sort, join, aggregate, traverse, or serialize.
2. Estimate time and space complexity for expected and worst-case data sizes.
3. Prefer simple structures until measured scale or latency requires optimization.
4. Reduce repeated work with indexing, caching, batching, or precomputation when invalidation is manageable.
5. Validate improvements with representative benchmarks or profiles.
6. Document tradeoffs and failure modes.

## Outputs

- Complexity analysis
- Data structure recommendation
- Performance fix or review
- Benchmark or profiling guidance

## Documentation

- [MDN JavaScript data structures](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Data_structures)
- [Python data structures tutorial](https://docs.python.org/3/tutorial/datastructures.html)
- [Redis data types](https://redis.io/docs/latest/develop/data-types/)
