# MikroTik DDNS Scripts

RouterOS scripts that send the router's public IPv6 address to the [worker's](../worker/) `POST /ddns/update` endpoint whenever the DHCPv6 client receives a new prefix.

Requires RouterOS 7.13 or newer (`:serialize`). Tested on 7.24.5.

## Files

| File                     | Install as                   | Purpose                                                               |
| ------------------------ | ---------------------------- | --------------------------------------------------------------------- |
| `cf-helpers.rsc`         | script `cf-helpers`          | Defines the global function `getPublicIpv6`                           |
| `cf-ddns.rsc`            | script `cf-ddns`             | Builds the JSON payload and posts it to the worker                    |
| `dhcpv6-client-hook.rsc` | script of the DHCPv6 client  | Runs `cf-ddns` one second after a valid prefix was delegated          |

The script names matter: `cf-ddns` runs `cf-helpers` by name, the hook runs `cf-ddns` by name.

## Placeholders

| Placeholder                     | File             | Value                                                                  |
| ------------------------------- | ---------------- | ---------------------------------------------------------------------- |
| `<IPV6_POOL_NAME>`              | `cf-helpers.rsc` | IPv6 pool the DHCPv6 client creates from the delegated prefix          |
| `<CF_API_TOKEN>`                | `cf-ddns.rsc`    | The worker's `AUTH_TOKEN_DDNS`                                         |
| `<CF_ZONE_ID>`, `<CF_ZONE_TOKEN>` | `cf-ddns.rsc`  | Cloudflare zone ID and an API token with DNS edit permission for it    |
| `<CF_RECORD_ID_*>`              | `cf-ddns.rsc`    | IDs of the `AAAA` records to update                                    |

Also replace `dns.example.org` in `cf-ddns.rsc` with the worker's domain.

`getPublicIpv6` returns the first address assigned from the pool, without prefix length. Each zone needs its own entry in `zones`, separated by `;`:

```routeros
"zones"={
  { "token"="..."; "zoneId"="..."; "records"={ "..."; "..." } };
  { "token"="..."; "zoneId"="..."; "records"={ "..." } }
}
```

## Installation

1. Upload the three `.rsc` files to the router (WinBox, WebFig or `scp`) after filling in the placeholders.
2. Create the scripts and attach the hook to the DHCPv6 client on the WAN interface:

   ```routeros
   /system/script/add name=cf-helpers source=[/file/get cf-helpers.rsc contents]
   /system/script/add name=cf-ddns source=[/file/get cf-ddns.rsc contents]
   /ipv6/dhcp-client/set [find interface=<WAN_INTERFACE>] script=[/file/get dhcpv6-client-hook.rsc contents]
   ```

3. Delete the uploaded files, `cf-ddns.rsc` contains tokens.
4. Test once by hand with `/system/script/run cf-ddns` and check `/log/print where message~"Cloudflare"`. The log line has to contain the address; the worker's response is not logged (`keep-result=no`).
