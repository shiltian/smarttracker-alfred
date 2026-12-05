#!/bin/zsh

emulate -L zsh
setopt extended_glob
export LC_ALL=en_US.UTF-8

tracking=${1-}
tracking=${tracking##[[:space:]]#}
tracking=${tracking%%[[:space:]]#}
requested_carrier=''
if [[ $tracking =~ '^([A-Za-z]+)([[:blank:]]+(.+))?$' ]]; then
  case ${(U)match[1]} in
    UPS|USPS|FEDEX|FEDEXSCAN|FIC|DHL|AMAZON|ONTRAC)
      requested_carrier=${(U)match[1]}
      tracking=${match[3]-} ;;
  esac
fi
separators=$'[[:blank:]\u00a0\u2009\u202f\u2010\u2011\u2012\u2013\u2014\u2212-]'
tracking=${tracking//${~separators}/}
export LC_ALL=C
tracking=${(U)tracking}

show_hint() {
  printf '{"items":[{"title":"%s","subtitle":"%s","valid":false,"icon":{"path":"icon.png"}}]}\n' "$1" "$2"
}

if [[ -z $tracking ]]; then
  show_hint 'Enter a tracking number' 'Example 1Z9999999999999999'
  exit 0
fi

# DHL prints the license-plate data identifier in parentheses on some labels.
if [[ $tracking =~ '^\(J\)(JD[0-9]{14,24})$' ]]; then
  tracking="J$match[1]"
fi

# FedEx FDX1D stores the tracking field in characters 21–34. ASTRA uses 17–28.
fedex_barcode=$tracking
if [[ $fedex_barcode == (']C0'|']C1')* ]]; then
  fedex_barcode=${fedex_barcode:3}
fi
if [[ ( -z $requested_carrier && $fedex_barcode =~ '^96[0-9]{32}$' ) ||
      ( $requested_carrier == FEDEXSCAN && $fedex_barcode =~ '^[0-9]{34}$' ) ]]; then
  tracking=${fedex_barcode:20}
  tracking=${tracking#00}
  requested_carrier=FEDEX
elif [[ $requested_carrier == FEDEXSCAN ]]; then
  if [[ ! $fedex_barcode =~ '^[A-Z0-9]{16}[0-9]{12}[A-Z0-9]{4}$' ]]; then
    show_hint 'Enter a FedEx barcode' 'Paste a 32-character ASTRA or 34-digit FDX1D barcode.'
    exit 0
  fi
  tracking=${fedex_barcode[17,28]}
  requested_carrier=FEDEX
fi

# USPS Publication 199 uses alternating weights of 1 and 3 from the right.
valid_usps_pic() {
  local code=$1
  local -i position total=0 weight=1
  for (( position = ${#code}; position > 0; --position )); do
    (( total += code[position] * weight ))
    (( weight = 4 - weight ))
  done
  (( total % 10 == 0 ))
}

valid_s10_check_digit() {
  local code=$1
  local -a weights=(8 6 4 2 3 5 9 7)
  local -i position total=0 check_digit
  for (( position = 1; position <= ${#weights}; ++position )); do
    (( total += code[position + 2] * weights[position] ))
  done
  (( check_digit = 11 - total % 11 ))
  case $check_digit in
    10) check_digit=0 ;;
    11) check_digit=5 ;;
  esac
  (( check_digit == code[11] ))
}

usps_pic_22='9[2-5][0-9]{20}'
usps_pic_26='9[2-4][0-9]{24}'
typeset -a usps_ids=()
read_usps_barcode() {
  local barcode=$1
  local group_separator=$'\x1d'
  if [[ $barcode == (']C1'|']D2')* ]]; then
    barcode=${barcode:3}
  fi

  # Preserve the ZIP boundary in scanner data or parenthesized GS1 fields.
  barcode=${barcode/#\(420\)/420}
  if [[ $barcode =~ '^420([0-9]{5}|[0-9]{9})\((9[2-5])\)([0-9]+)$' ]]; then
    barcode="420${match[1]}${group_separator}${match[2]}${match[3]}"
  elif [[ $barcode =~ '^\((9[2-5])\)([0-9]+)$' ]]; then
    barcode="${match[1]}${match[2]}"
  fi

  # A 34-digit barcode can hold ZIP+4 and a 22-digit ID, or ZIP and a 26-digit ID.
  if [[ $barcode =~ "^420[0-9]{9}${group_separator}?($usps_pic_22)\$" ]]; then
    usps_ids+=("$match[1]")
  fi
  if [[ $barcode =~ "^420[0-9]{5}${group_separator}?($usps_pic_22|$usps_pic_26)\$" ]]; then
    usps_ids+=("$match[1]")
  fi
  if [[ $barcode != "$1" && $barcode =~ "^($usps_pic_22|$usps_pic_26)\$" ]]; then
    usps_ids+=("$barcode")
  fi
}

if [[ -z $requested_carrier || $requested_carrier == USPS ]]; then
  read_usps_barcode "$tracking"
fi

if (( ${#usps_ids} > 1 )); then
  typeset -a checked_ids=()
  for number in "${usps_ids[@]}"; do
    if valid_usps_pic "$number"; then
      checked_ids+=("$number")
    fi
  done
  if (( ${#checked_ids} == 1 )); then
    usps_ids=("${checked_ids[@]}")
  fi
fi

if (( ${#usps_ids} )); then
  tracking=$usps_ids[1]
elif [[ ! $tracking =~ '^[A-Z0-9]{5,50}$' ]]; then
  show_hint 'Enter one tracking number' 'Use 5–50 letters or digits. Spaces and hyphens are ignored.'
  exit 0
fi

typeset -a carriers=()
usps_detail=''
amazon_site='track.amazon.com'
if [[ $tracking =~ '^(A1|UK|FR|IT|ES)[0-9]{10}$' ]]; then
  case $match[1] in
    A1|UK) amazon_site='track.amazon.co.uk' ;;
    FR) amazon_site='track.amazon.fr' ;;
    IT) amazon_site='track.amazon.it' ;;
    ES) amazon_site='track.amazon.es' ;;
  esac
fi

if (( ${#usps_ids} )); then
  carriers+=(USPS)
  if (( ${#usps_ids} > 1 )); then
    usps_detail='Possible barcode reading'
  fi
elif [[ -n $requested_carrier ]]; then
  case $requested_carrier in
    UPS) carriers+=(UPS) ;;
    USPS) carriers+=(USPS) ;;
    FEDEX) carriers+=(FedEx) ;;
    FIC) carriers+=('FedEx International Connect') ;;
    DHL) carriers+=(DHL) ;;
    AMAZON) carriers+=('Amazon Shipping') ;;
    ONTRAC) carriers+=(OnTrac) ;;
  esac
elif [[ $tracking =~ '^(1Z[A-Z0-9]{16}|T[0-9]{10})$' ]]; then
  carriers+=(UPS)
elif [[ $tracking =~ '^MI[0-9]{6}[A-Z0-9]{1,22}$' ]]; then
  carriers+=('UPS Mail Innovations')
elif [[ $tracking =~ '^DT[0-9]{12}$' ]]; then
  carriers+=(FedEx)
elif [[ $tracking =~ '^TBA[0-9]{9,20}$' || $amazon_site != track.amazon.com ]]; then
  carriers+=('Amazon Shipping')
elif [[ $tracking =~ '^(GM[A-Z0-9]{8,37}|(3S|JVGL|VGL)[A-Z0-9]{6,})$' ]]; then
  carriers+=('DHL eCommerce')
elif [[ $tracking =~ '^JJD[0-9]{10}$' ]]; then
  carriers+=('DHL Express')
elif [[ $tracking =~ '^(JJD[0-9]{11,24}|JD[0-9]{14,24})$' ]]; then
  carriers+=(DHL)
elif [[ $tracking =~ '^[A-Z]{2}[0-9]{9}[A-Z]{2}$' ]]; then
  # S10 contains the issuing country. A foreign-issued ID can be used for a US handoff.
  case $tracking in
    *US) carriers+=(USPS) ;;
    RX*DE) carriers+=('DHL eCommerce') ;;
  esac
  if [[ $tracking != *US && $tracking == [CELRV]* ]]; then
    if valid_s10_check_digit "$tracking"; then
      carriers+=(USPS)
      usps_detail='Try for U.S. delivery'
    elif [[ $tracking == (LS|LX)* ]]; then
      carriers+=(OnTrac)
    fi
  fi
elif [[ $tracking =~ '^([CD][0-9]{10,}|(1LS|LS|LX|BN)[A-Z0-9]{7,})$' ]]; then
  carriers+=(OnTrac)
elif [[ $tracking =~ '^[0-9]+$' ]]; then
  # Preserve length-based overlaps, with the USPS prefixes ranked first.
  if [[ $tracking =~ "^(91[0-9]{14,20}|9[2-5][0-9]{18,20}|$usps_pic_26|70[0-9]{18})\$" ]]; then
    carriers+=(USPS)
  elif [[ $tracking =~ '^82[0-9]{8}$' ]]; then
    carriers+=(USPS)
    usps_detail='Possible legacy Global Express Guaranteed number'
  fi

  case ${#tracking} in
    12|14|15|20|22) carriers+=(FedEx) ;;
  esac

  case ${#tracking} in
    9|12) carriers+=(UPS) ;;
    10) carriers+=('DHL Express') ;;
    14|16|25) carriers+=('DHL eCommerce') ;;
    18) carriers+=('UPS Mail Innovations') ;;
  esac

  if (( ${#tracking} == 16 )) && [[ $tracking != 91* ]]; then
    carriers+=(USPS)
    usps_detail='Possible redelivery notice'
  fi
fi

detail='Open tracking page'
if (( ${#carriers} > 1 )); then
  detail='Possible carrier'
fi

separator=''
emit_result() {
  local title=$1 logo=$2 url=$3 subtitle=$4 number=${5:-$tracking}
  # Only fixed strings and the validated ASCII tracking ID enter the JSON.
  printf '%s{"title":"%s","subtitle":"%s · %s","arg":"%s","icon":{"path":"icons/%s.png"},"valid":true}' \
    "$separator" "$title" "$number" "$subtitle" "$url" "$logo"
  separator=','
}

printf '{"items":['
if (( ! ${#usps_ids} )); then
  usps_ids=("$tracking")
fi
for carrier in "${carriers[@]}"; do
  case $carrier in
    UPS|'UPS Mail Innovations')
      emit_result "$carrier" ups "https://www.ups.com/track?loc=en_US&tracknum=$tracking" "$detail" ;;
    USPS)
      for number in "${usps_ids[@]}"; do
        emit_result "$carrier" usps "https://tools.usps.com/go/TrackConfirmAction?tLabels=$number" "${usps_detail:-$detail}" "$number"
      done ;;
    FedEx)
      emit_result "$carrier" fedex "https://www.fedex.com/wtrk/track/?trknbr=$tracking" "$detail" ;;
    'FedEx International Connect')
      emit_result "$carrier" fedex "https://fictracking.fedex.com/?MyFICNumber=$tracking" "$detail" ;;
    DHL|'DHL Express'|'DHL eCommerce')
      emit_result "$carrier" dhl "https://www.dhl.com/us-en/home/tracking.html?submit=1&tracking-id=$tracking" "$detail" ;;
    'Amazon Shipping')
      emit_result "$carrier" amazon "https://$amazon_site/tracking/$tracking" "$detail" ;;
    OnTrac)
      emit_result "$carrier" ontrac "https://www.ontrac.com/tracking/?number=$tracking" "$detail" ;;
  esac
done
emit_result '17TRACK' 17track "https://t.17track.net/en?nums=$tracking" 'Search supported carriers'
printf ']}\n'
