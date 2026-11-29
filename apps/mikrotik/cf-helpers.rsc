:global getPublicIpv6 do={
  # replace <IPV6_POOL_NAME> with the name of an ipv6 address pool
  # usually it is created by a DHCPv6 client
  :local full [ /ipv6/address/get [ find where from-pool="<IPV6_POOL_NAME>" ] address ]
  :local address [ :pick $full 0 [:find $full "/"] ]

  :return $address
}
