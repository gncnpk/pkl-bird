![pkl-bird](assets/pkl-bird-banner-v5.png)

# pkl-bird

Typed Pkl package that renders BIRD 3.4 configuration.

Reference: https://bird.nic.cz/doc/bird-3.4.0.html

Filters are not typed. Filter bodies stay in `rawBlocks` by design. Channels and protocols reference filters by name.

This is the same library as the `cz.nic.bird` package in
[apple/pkl-pantry](https://github.com/apple/pkl-pantry) (PR #258), kept in sync
with it. The module is therefore named `cz.nic.bird.Config` in both places.

## Usage

Amend `Config.pkl` and set properties at the top level. The rendered
`bird.conf` text is `output.text`, produced by the built-in annotation-guided
`Renderer` (a `ValueRenderer` subclass).

```pkl
amends "Config.pkl"

localAsn = 65000
routerId = "192.0.2.1"
hostname = "router1"

sessions {
  new {
    name = "transit1"
    asn = 65001
    neighbor = "2001:db8:10::1"
    role = "customer"
    interface = "eth0"
    channels {
      new { family = "ipv6"; importAll = true; exportAll = true }
    }
  }
}
```

```sh
pkl eval examples/full.pkl
```

Timer fields use native Pkl `Duration` values, for example `interval = 1500.ms`
and `scanTime = 10.s`. Options BIRD requires explicitly are required here too:
there are no implicit render-time defaults. For RPKI that means `remote` plus
at least one ROA/ASPA table, and ASPA needs explicit `minVersion = 2`.

## Coverage

Typed support:

- Global options at module top level (no wrapper): router ID, hostname, domain, logging, debug, time formats, BGP listen address, MRT dump, watchdog, CLI socket, graceful restart wait, structured extra options
- Includes, constants, and tables: IPv4, IPv6, SADR, VPN, ROA4, ROA6, ASPA, Flowspec, Ethernet, MPLS
- Channels: family, table, IGP table, preference, import and export table, filter names, none and all modes, limits, keep filtered, RPKI reload, next hop behavior, extended next hop, gateway, check link, structured extra options
- BGP templates and sessions: roles, neighbor, local ASN and address, interface, source address, multihop, TTL security, password, passive, timers, graceful restart, route refresh, hostname advertisement, capabilities, first AS enforcement, local AS handling, MED and path metric options, next hop behavior, BFD, check link, strict bind, VRF, MPLS, extended messages, community handling, Add Paths, route limit, channels, structured extra options
- RPKI: ROA4, ROA6, ASPA, RTR version range, refresh, retry, expire, ignore max length, TCP and SSH transport. `remote` and at least one table are required; unset optional fields are omitted so BIRD's own defaults apply
- BMP: station address, port, name, description, monitoring
- BFD: interface patterns, intervals, multiplier, authentication, password
- Kernel, device, direct, static, and pipe protocols
- Static routes: via, device, blackhole, unreachable, prohibit, recursive, preference
- Generic structured protocols for OSPF, Babel, RIP, RadV, L3VPN, MPLS, Aggregator, and other BIRD protocols, using nested `Option` trees plus typed channels

Validation includes ASN and port ranges, protocol name shape, unique BGP session and template names, interface versus multihop conflicts, ASPA requiring RTR version 2, RTR version range order, channel import and export mode conflicts, and static route action conflicts.

## Migrating from `Bird.pkl`

Earlier versions exposed `Bird.Config` plus `Bird.render(config)`. That API is
gone; `Bird.pkl` was replaced by `Config.pkl`:

- `import "Bird.pkl"` + `new Bird.Config { ... }` becomes `amends "Config.pkl"`
  with properties at the top level; drop the `output { text = Bird.render(...) }`
  block.
- The `global { ... }` wrapper is flattened: `routerId`, `hostname`, logging,
  watchdog, and friends are top-level properties.
- Convenience toggles (`kernel`, `device`, `directIpv6`, `staticRoutes`,
  singular `rpki`) and BGP convenience channel properties (`importFilter`,
  `exportFilter`, `importTable`, `exportTable` on sessions/templates) were
  removed. Declare protocols and channels explicitly; an empty `channels`
  listing now renders no channel instead of an injected IPv6 channel.
- Millisecond/second integer fields became `Duration` fields
  (`intervalMs = 1500` becomes `interval = 1500.ms`).
- Root `localAsn` is optional, but then every session and template must set
  its own; this is enforced by type constraints on the listings.
- Unnamed protocols render unnamed instead of getting generated names.

## Limits

- No filter DSL. Filters remain raw BIRD text in `rawBlocks`.
- Generic protocols use structured `Option` trees, so option names and values inside OSPF areas, Babel interfaces, RIP interfaces, RadV interfaces, and similar nested blocks are not fully typed yet.
- Some rare BIRD options are available only through `extraOptions`.
- Generated config still needs `bird -p` parse checking before deployment.

## Tests

Golden output: `tests/full.expected.conf`

Invalid config test: `tests/invalid-interface-multihop.pkl` should fail Pkl evaluation because a BGP session cannot set both interface and multihop.
