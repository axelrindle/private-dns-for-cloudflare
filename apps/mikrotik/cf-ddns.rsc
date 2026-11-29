# see cf-helpers.rsc
/system/script/run cf-helpers

:local publicIpv6Address [ $getPublicIpv6 ]

:log info "Updating Cloudflare DNS records with AAAA $publicIpv6Address"

:local payload [ :serialize to=json {
  "ipv6"=$publicIpv6Address;
  "zones"={
    {
      "token"="<CF_ZONE_TOKEN>";
      "zoneId"="<CF_ZONE_ID>";
      "records"={
        "<CF_RECORD_ID_1>";
        "<CF_RECORD_ID_2>"
      }
    }
  }
} ]

:local apiToken "<CF_API_TOKEN>"

/tool/fetch http-method=post \
  url="https://dns.example.org/ddns/update" \
  http-header-field="content-type:application/json,authorization:bearer $apiToken" \
  http-data="$payload" \
  keep-result=no
