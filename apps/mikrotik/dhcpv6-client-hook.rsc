:if ( $"pd-valid" = "1" ) do={

  # delay by one second to allow
  # for the new ipv6 to be applied
  :delay 1000ms

  /system/script/run cf-ddns

}
