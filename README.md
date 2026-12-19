![pkl-bird](assets/pkl-bird-banner.png?v=2)

# pkl-bird

Typed Pkl package that renders BIRD 3.4 configuration.

Reference: https://bird.nic.cz/doc/bird-3.4.0.html

Filters are not typed. Filter bodies stay in `rawBlocks` by design. Channels and protocols reference filters by name.

## Usage

```sh
pkl eval examples/full.pkl
```

## Coverage

Typed support:

- Global options: router ID, hostname, domain, logging, debug, time formats, BGP listen address, MRT dump, watchdog, CLI socket, graceful restart wait, structured extra options
- Includes, constants, and tables: IPv4, IPv6, SADR, VPN, ROA4, ROA6, ASPA, Flowspec, Ethernet, MPLS
- Channels: family, table, IGP table, preference, import and export table, filter names, none and all modes, limits, keep filtered, RPKI reload, next hop behavior, extended next hop, gateway, check link, structured extra options
- BGP templates and sessions: roles, neighbor, local ASN and address, interface, source address, multihop, TTL security, password, passive, timers, graceful restart, route refresh, hostname advertisement, capabilities, first AS enforcement, local AS handling, MED and path metric options, next hop behavior, BFD, check link, strict bind, VRF, MPLS, extended messages, community handling, Add Paths, route limit, channels, structured extra options
- RPKI: ROA4, ROA6, ASPA, RTR version range, refresh, retry, expire, ignore max length, TCP and SSH transport
- BMP: station address, port, name, description, monitoring
- BFD: interface patterns, intervals, multiplier, authentication, password
- Kernel, device, direct, static, and pipe protocols
- Static routes: via, device, blackhole, unreachable, prohibit, recursive, preference
- Generic structured protocols for OSPF, Babel, RIP, RadV, L3VPN, MPLS, Aggregator, and other BIRD protocols, using nested `Option` trees plus typed channels

Validation includes ASN and port ranges, protocol name shape, unique BGP session and template names, interface versus multihop conflicts, ASPA requiring RTR version 2, RTR version range order, channel import and export mode conflicts, and static route action conflicts.

## Limits

- No filter DSL. Filters remain raw BIRD text in `rawBlocks`.
- Generic protocols use structured `Option` trees, so option names and values inside OSPF areas, Babel interfaces, RIP interfaces, RadV interfaces, and similar nested blocks are not fully typed yet.
- Some rare BIRD options are available only through `extraOptions`.
- Generated config still needs `bird -p` parse checking before deployment.

## Tests

Golden output: `tests/full.expected.conf`

Invalid config test: `tests/invalid-interface-multihop.pkl` should fail Pkl evaluation because a BGP session cannot set both interface and multihop.
