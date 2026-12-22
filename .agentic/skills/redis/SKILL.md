---
name: redis
description: Design, review, operate, and troubleshoot Redis used strictly as a cache, covering cache keys, TTLs, invalidation, cache-miss handling, eviction, memory, clustering, and production performance. Redis must never hold authoritative state.
---

# Redis

## Purpose

Use Redis only as a cache. Our Redis instances are not durable: data persistence is not guaranteed, and contents may be flushed, evicted, or lost at any moment, including on restart or failover. The application must still behave correctly, only more slowly. Because of this, Redis is never a database, queue, session store, lock service, or source of truth.

## Use When

- Designing cache keys, TTLs, invalidation, and cache-miss fallback.
- Choosing Redis data structures for cached values.
- Debugging cache inconsistency, stampedes, eviction, latency, memory pressure, or connection issues.
- Reviewing Redis production readiness.
- Identifying and migrating existing non-cache Redis usage (sessions, queues, pub/sub, streams, locks, counters) to an authoritative store.

## Inputs

- Redis version, topology, persistence mode, and client library
- Key patterns, TTLs, memory usage, command usage, and workload shape
- Authoritative source for each cached value, and staleness tolerance
- Metrics, slow logs, and incident details

## Process

1. Confirm Redis is acting only as a cache. Flag any use as a primary store, queue, session store, lock service, counter, or stream processor as a defect to migrate, never a pattern to copy.
2. Confirm every cached value is reconstructible from an authoritative source and that cache misses are handled as routine.
3. Choose data structures and key patterns for access patterns and memory usage, with a version component in keys.
4. Define an explicit TTL and invalidation for every entry.
5. Avoid unbounded keys, large values, and blocking commands.
6. Review eviction policy, replication, failover, and monitoring.
7. Validate latency, memory, and behavior with an empty cache under realistic load.

## Outputs

- Redis design or troubleshooting plan
- Key, TTL, and data structure guidance
- Operational and consistency risks
- Verification steps

## Documentation

- [Redis documentation](https://redis.io/docs/latest/)
- [Redis data types](https://redis.io/docs/latest/develop/data-types/)
- [Redis commands](https://redis.io/docs/latest/commands/)
