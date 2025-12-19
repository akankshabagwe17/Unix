#!/bin/bash -x
##################################################################
# Description: Configure /etc/resolv.conf
#
# Crated by Jewsco on November 30, 2016
# Last updated: 
##################################################################
ResolvConf=/etc/resolv.conf
DateTime=$(date +%d%b%Y_%H%M%S)

Subscribe="/usr/sbin/subscription-manager"
Rpm="/bin/rpm"
Curl="/usr/bin/curl"
Yum="/usr/bin/yum"
Dmidecode="/usr/sbin/dmidecode"

echo
echo "+---------------------------------------------------------+"
echo "|        Subscription Manager for RHN Satellite 6         |"
echo "+---------------------------------------------------------+"
echo


## Check subscription manager is installed
rpm -q --quiet subscription-manager 2> /dev/null
if [ "$?" -ne 0 ]; then
        echo
        echo "FAILED, missing subscription-manager RPM! Please install it manually, get the RPM from cmilsbsys1"
        echo
        echo "e.g. rpm -ivh subscription-manager-version.x.x.x.x86_64.rpm"
        echo
        exit 1
fi

## Check if previoulsy subscribed to Classic Satellite
if [ -f /etc/sysconfig/rhn/systemid ]; then
        echo
        echo "The server `hostname` has been previously subscirbe in classic Satelllite."
        echo "It will be migrated to subscription-manager."
        echo
        ## Move the file to some other backup directory
        mv -i /etc/sysconfig/rhn/systemid $HOME
fi

Release=$(cat /etc/redhat-release 2> /dev/null | awk '{print $7}' | cut -d\. -f1)

case "$Release" in

 	"7") OS=RHEL7
		RHEL_KEY="rhel7x_server_latest_key"
		HAKey="rhel7x_HA_key"
		HARepo="rhel-ha-for-rhel-7-server-rpms"
		OptRepo="rhel-7-server-optional-rpms"
                ExtRepo="rhel-7-server-extras-rpms"
 	;;
 	"6") OS=RHEL6
      		RHEL_KEY="rhel6x_server_latest_key"
      		HAKey="rhel6x_HA_key"
      		HARepo="rhel-ha-for-rhel-6-server-rpms"
                OptRepo="rhel-6-server-optional-rpms"
      		[ ! -f /etc/pki/product/69.pem ] && cat > /etc/pki/product/69.pem << __EOD__
-----BEGIN CERTIFICATE-----
MIIGDTCCA/WgAwIBAgIJALDxRLt/tVAxMA0GCSqGSIb3DQEBBQUAMIGuMQswCQYD
VQQGEwJVUzEXMBUGA1UECAwOTm9ydGggQ2Fyb2xpbmExFjAUBgNVBAoMDVJlZCBI
YXQsIEluYy4xGDAWBgNVBAsMD1JlZCBIYXQgTmV0d29yazEuMCwGA1UEAwwlUmVk
IEhhdCBFbnRpdGxlbWVudCBQcm9kdWN0IEF1dGhvcml0eTEkMCIGCSqGSIb3DQEJ
ARYVY2Etc3VwcG9ydEByZWRoYXQuY29tMB4XDTE2MTAyMDE1Mzg0NFoXDTM2MTAx
NTE1Mzg0NFowRDFCMEAGA1UEAww5UmVkIEhhdCBQcm9kdWN0IElEIFtmOWJjODdk
NC1iMGM1LTQzNzgtOGM4Mi0xYjYxMDk4YjQ3OTldMIICIjANBgkqhkiG9w0BAQEF
AAOCAg8AMIICCgKCAgEAxj9J04z+Ezdyx1U33kFftLv0ntNS1BSeuhoZLDhs18yk
sepG7hXXtHh2CMFfLZmTjAyL9i1XsxykQpVQdXTGpUF33C2qBQHB5glYs9+d781x
8p8m8zFxbPcW82TIJXbgW3ErVh8vk5qCbG1cCAAHb+DWMq0EAyy1bl/JgAghYNGB
RvKJObTdCrdpYh02KUqBLkSPZHvo6DUJFN37MXDpVeQq9VtqRjpKLLwuEfXb0Y7I
5xEOrR3kYbOaBAWVt3mYZ1t0L/KfY2jVOdU5WFyyB9PhbMdLi1xE801j+GJrwcLa
xmqvj4UaICRzcPATP86zVM1BBQa+lilkRQes5HyjZzZDiGYudnXhbqmLo/n0cuXo
QBVVjhzRTMx71Eiiahmiw+U1vGqkHhQNxb13HtN1lcAhUCDrxxeMvrAjYdWpYlpI
yW3NssPWt1YUHidMBSAJ4KctIf91dyE93aStlxwC/QnyFsZOmcEsBzVCnz9GmWMl
1/6XzBS1yDUqByklx0TLH+z/sK9A+O2rZAy1mByCYwVxvbOZhnqGxAuToIS+A81v
5hCjsCiOScVB+cil30YBu0cH85RZ0ILNkHdKdrLLWW4wjphK2nBn2g2i3+ztf+nQ
ED2pQqZ/rhuW79jcyCZl9kXqe1wOdF0Cwah4N6/3LzIXEEKyEJxNqQwtNc2IVE8C
AwEAAaOBljCBkzAJBgNVHRMEAjAAMDAGCysGAQQBkggJAUUBBCEMH1JlZCBIYXQg
RW50ZXJwcmlzZSBMaW51eCBTZXJ2ZXIwFAYLKwYBBAGSCAkBRQIEBQwDNi45MBcG
CysGAQQBkggJAUUDBAgMBng4Nl82NDAlBgsrBgEEAZIICQFFBAQWDBRyaGVsLTYs
cmhlbC02LXNlcnZlcjANBgkqhkiG9w0BAQUFAAOCAgEAQH7vJFok9OZu6kc6Bi2T
ipLFz5tzfYc/VMJvciQdUh1OaZqGMwXvmmMJ2rNdFTym9wXmyCBQP/TG51UlguQC
m+QmShbgYklLn7DecDUqq/Pmweg1ea+Fg8KGkZ67H4GE/M9fUSQUCPHScKlGRVex
MQBbUjXOSZHAR3J4AGC3/rc+gk4KyzAQCHLa4eG491Z1rvsZ+7dPlOL3Q49C9LBo
uvitm63GuJ9cfutuyanEOS8uHfoyHF8G5YwTuahSGlDh/unpp4bMGssGIN9b2qn/
rST2tJoWc84wT50M2mt7WrTLctsNVbYqLUJbxXH65uD5gmmDcFtMDs5KeHw4I076
VfFRzYp1Avhkjv/wwXJXcQzZFl13rR1Fst9J3fRZdFO0S5hmhfWVgwMWsswbSSbS
o+80iri2+J8S3ezVSt8ksGKrDdvXa4qpcMw76AjI9BGwB1n1LWfl3Dy8k/7rzFQu
xqhd2MDFWg98wktDVHtpo12tR8r+GKmXz4jv9wGo87Uqul5UD3rbaI2tjdE9kw9R
PaPbbQrNiYqwefc/GR2+p6dcvFp39QxVmuWOhSKhMYqN6SmEjFaBvdSxuriG1Lr4
okyYcT+6CA6ifJcSLc6zwaGFkE9Q1vKbdWCBLl76HKwEHkPPrgxX4a6SXYUDmVf0
BwGiy3ZEjkNSgGTUsYhGZ4g=
-----END CERTIFICATE-----
__EOD__

        ;;
 	"5") OS=RHEL5
      		RHEL_KEY="rhel5x_server_latest_key"
      		HAKey="rhel5x_HA_key"
      		HARepo="rhel-ha-for-rhel-5-server-rpms"
      		ExtendedCycleRepo="rhel-5-server-els-rpms"
      		[ ! -f /etc/pki/product/69.pem ] && cat > /etc/pki/product/69.pem << __EOD__
-----BEGIN CERTIFICATE-----
MIIGDjCCA/agAwIBAgIJALDxRLt/tUzEMA0GCSqGSIb3DQEBBQUAMIGuMQswCQYD
VQQGEwJVUzEXMBUGA1UECAwOTm9ydGggQ2Fyb2xpbmExFjAUBgNVBAoMDVJlZCBI
YXQsIEluYy4xGDAWBgNVBAsMD1JlZCBIYXQgTmV0d29yazEuMCwGA1UEAwwlUmVk
IEhhdCBFbnRpdGxlbWVudCBQcm9kdWN0IEF1dGhvcml0eTEkMCIGCSqGSIb3DQEJ
ARYVY2Etc3VwcG9ydEByZWRoYXQuY29tMB4XDTE0MDIyMDEwMjgxOVoXDTM0MDIx
NTEwMjgxOVowRDFCMEAGA1UEAww5UmVkIEhhdCBQcm9kdWN0IElEIFtiODZhYWQ2
NC0wM2NjLTRkZmYtOTI1NS0xMDc0NmVmNWZkZWZdMIICIjANBgkqhkiG9w0BAQEF
AAOCAg8AMIICCgKCAgEAxj9J04z+Ezdyx1U33kFftLv0ntNS1BSeuhoZLDhs18yk
sepG7hXXtHh2CMFfLZmTjAyL9i1XsxykQpVQdXTGpUF33C2qBQHB5glYs9+d781x
8p8m8zFxbPcW82TIJXbgW3ErVh8vk5qCbG1cCAAHb+DWMq0EAyy1bl/JgAghYNGB
RvKJObTdCrdpYh02KUqBLkSPZHvo6DUJFN37MXDpVeQq9VtqRjpKLLwuEfXb0Y7I
5xEOrR3kYbOaBAWVt3mYZ1t0L/KfY2jVOdU5WFyyB9PhbMdLi1xE801j+GJrwcLa
xmqvj4UaICRzcPATP86zVM1BBQa+lilkRQes5HyjZzZDiGYudnXhbqmLo/n0cuXo
QBVVjhzRTMx71Eiiahmiw+U1vGqkHhQNxb13HtN1lcAhUCDrxxeMvrAjYdWpYlpI
yW3NssPWt1YUHidMBSAJ4KctIf91dyE93aStlxwC/QnyFsZOmcEsBzVCnz9GmWMl
1/6XzBS1yDUqByklx0TLH+z/sK9A+O2rZAy1mByCYwVxvbOZhnqGxAuToIS+A81v
5hCjsCiOScVB+cil30YBu0cH85RZ0ILNkHdKdrLLWW4wjphK2nBn2g2i3+ztf+nQ
ED2pQqZ/rhuW79jcyCZl9kXqe1wOdF0Cwah4N6/3LzIXEEKyEJxNqQwtNc2IVE8C
AwEAAaOBlzCBlDAJBgNVHRMEAjAAMDAGCysGAQQBkggJAUUBBCEMH1JlZCBIYXQg
RW50ZXJwcmlzZSBMaW51eCBTZXJ2ZXIwFQYLKwYBBAGSCAkBRQIEBgwENS4xMTAX
BgsrBgEEAZIICQFFAwQIDAZ4ODZfNjQwJQYLKwYBBAGSCAkBRQQEFgwUcmhlbC01
LHJoZWwtNS1zZXJ2ZXIwDQYJKoZIhvcNAQEFBQADggIBAGLC8WIRoN/uDN0CMrpj
Ybg0hPZy6nBkdu6fhWYo/Nukse98gRFp+mCWLGIQNBnbRFn8bpMJQaz5DVz76SEA
c4/WwZvHbyLmz9wlwROKzPiM4DGmwU26Su9ekpOb9AUk1B7rxljekxAy+Wrc4wWl
otRZt1H84zs7bkmjO80M721HU5IyP9QE5gjBWi26+7ADJL/c+2bLgx5tY7T0ciTj
R6PjrTAtK/qEzO3jsNyoO+/pfCakb+TYXYSUzxzvpbzuCHbSRL0a11SldcIhrgFe
ony0+8g9Jx7NTnEmdIRyrnyP9EoZKHDjeG1kWzOhzCV8MoJZzlOyvo+rzXfNSzek
CDBa29Uu561ieHXvsQ1hWLqRMR8DfVZB3apglBCvr63LFw6adFbLkD/rRIVc0uGC
HiwM8iYcAp+zZEHAYBR0qrcZvAR46oq0+Jaf9faSE+NTQbDKmY2oLExihpd1oriE
tp+ElLyNfIJVlrGjCvA2opmu3yB983h0JrMMVy8S0XNa3d+3PLEPc9B0qbFs9/as
q6T3fgqzRvmHutfF61WvW7vS4c6iUSpTMzm4PnYgfYG93ZjeUdBfP5zI7MkQcRWl
iJ3NLnM2x3q/ecZdbqvr78Pa847amleTb35JrLp9BcuzS4PsKU+Lh8idp9bnCaac
Z903Bhv02k3JmVffGD6rTyM4
-----END CERTIFICATE-----
__EOD__

     		[ ! -f /etc/pki/product/204.pem ] && cat >  /etc/pki/product/204.pem << __EOD__
-----BEGIN CERTIFICATE-----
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
-----END CERTIFICATE-----
__EOD__

     		[ ! -f /etc/pki/product/83.pem ] && cat > /etc/pki/product/83.pem << __EOD__
-----BEGIN CERTIFICATE-----
MIIGOzCCBCOgAwIBAgIJALDxRLt/tUzIMA0GCSqGSIb3DQEBBQUAMIGuMQswCQYD
VQQGEwJVUzEXMBUGA1UECAwOTm9ydGggQ2Fyb2xpbmExFjAUBgNVBAoMDVJlZCBI
YXQsIEluYy4xGDAWBgNVBAsMD1JlZCBIYXQgTmV0d29yazEuMCwGA1UEAwwlUmVk
IEhhdCBFbnRpdGxlbWVudCBQcm9kdWN0IEF1dGhvcml0eTEkMCIGCSqGSIb3DQEJ
ARYVY2Etc3VwcG9ydEByZWRoYXQuY29tMB4XDTE0MDIyMDEwMjkwMVoXDTM0MDIx
NTEwMjkwMVowRDFCMEAGA1UEAww5UmVkIEhhdCBQcm9kdWN0IElEIFs5NDFiYWE0
YS05MzFhLTRlMzQtYWI3OC04Mzk3ZWFhN2ZmNDhdMIICIjANBgkqhkiG9w0BAQEF
AAOCAg8AMIICCgKCAgEAxj9J04z+Ezdyx1U33kFftLv0ntNS1BSeuhoZLDhs18yk
sepG7hXXtHh2CMFfLZmTjAyL9i1XsxykQpVQdXTGpUF33C2qBQHB5glYs9+d781x
8p8m8zFxbPcW82TIJXbgW3ErVh8vk5qCbG1cCAAHb+DWMq0EAyy1bl/JgAghYNGB
RvKJObTdCrdpYh02KUqBLkSPZHvo6DUJFN37MXDpVeQq9VtqRjpKLLwuEfXb0Y7I
5xEOrR3kYbOaBAWVt3mYZ1t0L/KfY2jVOdU5WFyyB9PhbMdLi1xE801j+GJrwcLa
xmqvj4UaICRzcPATP86zVM1BBQa+lilkRQes5HyjZzZDiGYudnXhbqmLo/n0cuXo
QBVVjhzRTMx71Eiiahmiw+U1vGqkHhQNxb13HtN1lcAhUCDrxxeMvrAjYdWpYlpI
yW3NssPWt1YUHidMBSAJ4KctIf91dyE93aStlxwC/QnyFsZOmcEsBzVCnz9GmWMl
1/6XzBS1yDUqByklx0TLH+z/sK9A+O2rZAy1mByCYwVxvbOZhnqGxAuToIS+A81v
5hCjsCiOScVB+cil30YBu0cH85RZ0ILNkHdKdrLLWW4wjphK2nBn2g2i3+ztf+nQ
ED2pQqZ/rhuW79jcyCZl9kXqe1wOdF0Cwah4N6/3LzIXEEKyEJxNqQwtNc2IVE8C
AwEAAaOBxDCBwTAJBgNVHRMEAjAAME0GCysGAQQBkggJAVMBBD4MPFJlZCBIYXQg
RW50ZXJwcmlzZSBMaW51eCBIaWdoIEF2YWlsYWJpbGl0eSAoZm9yIFJIRUwgU2Vy
dmVyKTAVBgsrBgEEAZIICQFTAgQGDAQ1LjExMBcGCysGAQQBkggJAVMDBAgMBng4
Nl82NDA1BgsrBgEEAZIICQFTBAQmDCRyaGVsLTUtc2VydmVyLWNsdXN0ZXIscmhl
bC01LWNsdXN0ZXIwDQYJKoZIhvcNAQEFBQADggIBAE729MBswnbv8k14bBRdtP9T
OS/xq8HKYYhUhz2FRXfbVxujciOI9xoptm/hql8v3NCyLbIhkWI/bVeDpNUOWLzX
Z859Zl/10CKfmZs440gACMK9SAvBgaM0KFekDfYcGAKITU8aELcyUWJisAgW+a61
2tixDAIrNKvZfOO1jjsaWw0/zKwUmxm0TEkNF/iuyT35ozqycLETFbvDjBNL6v62
oMeUziZGG9rfRP+nt0d4cRZ6XRvIv8sS2qL2cnyCE+bVOl/vJ6z8usJA153QXSE1
NTLw2B1L33IjXMNh0ynWtvS8G3AAiun1sQ/I/tPsZhqvOV+A0dtJKUFUUmglh+k1
gl7OWdg3STJAyQYX03n/jNpdGgbvP8ivaqJnc1/TGb4js7i85dQ2xJEuR5WuVCDE
KG8UQNyoN6v5HDlbGoU3c+5ttm1ZCMuGpN/WP/qLFoKZ0rigsYODG6xWVdpZFxvi
3l0VDaQJQcfDB64SkoYYimsTbyKcN0Ewr+nTA13tsbeQY+5/O+w6st8YLxHketyn
6lf3w+boqZCBow/su+b1u2h8BfpjXv2XgbcPlTHQvAtxYOXpjBZiUET5NgFuJHEl
6fCorJLLw7r19fsKxIDdrltP56xmaI0FgHO8dxCRKyBLUNJckAgfscIXHrcSCFJH
tUJJ1fzqMQwJLfcR8eua
-----END CERTIFICATE-----
__EOD__


        ;;
esac

Location=$(/bin/hostname | /bin/awk -F. '{print $1}' | /bin/cut -c1-3)

case "$Location" in

 	atl|mwh|MWH|ATL) 
		Site="DR"
        ;;
	cmi|CMI) 
		Site="Prod"
        ;;
esac


if [ -z "$1" ]; then
	echo "FAILED, missing Capsule name. Exiting" 
	exit 1
fi

CAPSULE="$1"

case "$CAPSULE" in

## Service Bureau

	"cmilsat03.amdocs.com")

		if [[ "$Site" == "DR" ]]; then
           		LKEY="--activationkey=SB_DR_key --activationkey=$RHEL_KEY"

		elif [[ "$Site" == "Prod" ]]; then
           		LKEY="--activationkey=SB_PR_key --activationkey=$RHEL_KEY"
		fi
	;;

	"mwhlvsbcapsule292.amdocs.com")

		if [[ "$Site" == "DR" ]]; then
           		LKEY="--activationkey=SB_DR_key --activationkey=$RHEL_KEY"

		elif [[ "$Site" == "Prod" ]]; then
           		LKEY="--activationkey=SB_PR_key --activationkey=$RHEL_KEY"
		fi
	;;

## Cricket / AIO
        "mwhlvatcapsule292.amdocs.com")

           	LKEY="--activationkey=AO_DR_key --activationkey=$RHEL_KEY"
	;;
        "mwhlvatcapsule293.amdocs.com")

           	LKEY="--activationkey=AO_DR_100_key --activationkey=$RHEL_KEY"
	;;
        "cmilvatcapsule292.amdocs.com")

           	LKEY="--activationkey=AO_PR_key --activationkey=$RHEL_KEY"
	;;

## Sprint

        "mwhlvspcapsule292.amdocs.com")

           	LKEY="--activationkey=SP_DR_key --activationkey=$RHEL_KEY"
	;;
        "cmilvspcapsule292.amdocs.com")

          	LKEY="--activationkey=SP_PR_key --activationkey=$RHEL_KEY"
	;;

## MetroPCS

        "mwhlvmpcapsule292.amdocs.com")

           	LKEY="--activationkey=MP_DR_key --activationkey=$RHEL_KEY"

	;;
        "cmilvmpcapsule292.amdocs.com")

           	LKEY="--activationkey=MP_PR_key --activationkey=$RHEL_KEY"
	;;

## Cablevision/Altice

        "mwhlvcbcapsule292.amdocs.com")

           	LKEY="--activationkey=CV_DR_key --activationkey=$RHEL_KEY"
	;;
        "cmilvcbcapsule292.amdocs.com")

           	LKEY="--activationkey=CV_PR_key --activationkey=$RHEL_KEY"
	;;

## Comcast Modesto

        "mwhlvcmdcapsule292.amdocs.com")

           	LKEY="--activationkey=CMD_DR_key --activationkey=$RHEL_KEY"
	;;

        "cmilvcmdcapsule292.amdocs.com")

           	LKEY="--activationkey=CMD_PR_key --activationkey=$RHEL_KEY"
	;;

## Comcast Enterprise

        "mwhlvcmecapsule292.amdocs.com")

           	LKEY="--activationkey=CME_DR_key --activationkey=$RHEL_KEY"
	;;

        "cmilvcmecapsule292.amdocs.com")

           	LKEY="--activationkey=CME_PR_key --activationkey=$RHEL_KEY"
	;;

## USCC WE 

        "mwhlvusccapsule292.amdocs.com")

           	LKEY="--activationkey=USC_DR_key --activationkey=$RHEL_KEY"
	;;

        "cmilvusccapsule292.amdocs.com")

           	LKEY="--activationkey=USC_PR_key --activationkey=$RHEL_KEY"
	;;

	*)
		echo "FAILED, Satellite Capsule[$CAPSULE] in the script. Exiting"
		exit 1

esac

## Cleanup
subscription-manager remove --all
subscription-manager unregister
subscription-manager clean
yum clean all
yum clean metadata


## Check connectivity to the capsule
echo "Checking the connection to the Satellite - $CAPSULE"
$Curl -k -s https://$CAPSULE  > /dev/null 2>&1
if [ "$?" -ne 0 ]; then
        echo
        echo "FAILED to connect to the $CAPSULE..Exiting."
        echo
        echo "Check the connectivity or DNS resolution."
        echo
        exit 1
fi

## Remove any remnant RPMs
if [ -f /etc/rhsm/ca/katello-server-ca.pem ] && [ `rpm -qa | grep -c katello-ca-consumer` -gt 0 ]; then
        $Rpm -e `$Rpm -qa |grep katello-ca-consumer`
fi

## Install katello-ca-consumer
echo
echo "Installing katello-ca-consumer-latest.noarch"
echo

wget --no-check-certificate https://$CAPSULE/pub/katello-ca-consumer-latest.noarch.rpm -O /tmp/${CAPSULE}-katello-ca-consumer-latest.noarch.rpm


if [ ! -f /tmp/${CAPSULE}-katello-ca-consumer-latest.noarch.rpm ]; then
   echo
   echo "Unable to download the katello-ca-consume. Exiting!"
   exit 1
fi

$Rpm -U /tmp/${CAPSULE}-katello-ca-consumer-latest.noarch.rpm

if [ "$?" -ne 0 ]; then
        echo
        echo "ERROR! Failed to download and install the Katello-ca-consumer."
        echo
        exit 1
fi

## Subscribe it now
echo
echo "Running Subscription Manager.."
echo
PATH=/usr/lib64/qt-3.3/bin:/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin:/root/bin

$Subscribe register --org="CMI-IT-UNIX" $LKEY --force


if [ $? -ne 0 ]; then
        echo
        echo "ERROR! Failed to subscribe, check the standard errors and logs."
        echo
        exit 1

else
        echo "++ Installing insights-client.."
        $Yum -y -q install insights-client

        echo
        echo "++ Registering client to the Satellite Insights.."
        insights-client --register

        echo
        echo "++ Running yum update yum.."
        $Yum -y -q update yum

        echo
        echo "++ Installing katello-agent.."
        $Yum -y -q install katello-agent

        ## Add Red Hat Enterprise Linux Server - Extended Life Cycle Support 5 for RHEL5 clients
        if [[ "$OS" == 'RHEL5' ]]; then

           echo
           echo "++ Found RHEL5 system, enabling Extended Life Cycle Support 5.."
           $Subscribe repos --enable="$ExtendedCycleRepo"
        fi

        ## Fix RHEL6 bugs
        if [[ "$OS" == 'RHEL6' ]]; then
           IsCACertOnrhsm=$(sed -n '/\[rhsm\]/,/\[rhsmcertd\]/p' /etc/rhsm/rhsm.conf  |grep ca_cert_dir |wc -l)
           if [ $IsCACertOnrhsm -lt 2 ]; then
              sed -i '/\[rhsm\]/a ca_cert_dir = \/etc\/rhsm\/ca\/' /etc/rhsm/rhsm.conf
           fi

           service goferd restart
           katello-package-upload
           $Subscribe repos --enable $OptRepo

        fi

        ## Fix RHEL7
        if [[ "$OS" == 'RHEL7' ]]; then
           echo
           echo "++ Found RHEL7 system, enabling optional repo.."
           $Subscribe repos --enable $OptRepo
           $Subscribe repos --enable $ExtRepo
        fi

        echo
        echo "++ Cleaning all yum cache.."
        $Yum clean all


        echo
        echo "+---------------------------------+"
        echo "| Satellite 6 Bootstrap complete! |"
        echo "+---------------------------------+"
        echo

fi

