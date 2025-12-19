#!/bin/bash

(echo HOSTNAME; echo IP_ADDRESS; echo GATEWAY; echo ETH_LINK; echo UPTIME; echo SSH; echo RUN-LEVEL; echo OS; echo OS_VERSION; echo SYSTEM_KERNEL; echo NTP_ENABLED ; echo NTP_STATUS; )|tr '\n' ','
echo
