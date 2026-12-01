#!/usr/bin/env bash
# <xbar.title>Ethernet Link Speed</xbar.title>
# <xbar.desc>Shows the negotiated speed of wired Ethernet links and warns when one drops below 1 Gbit/s.</xbar.desc>
# <xbar.author>Werner Robitza</xbar.author>
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>false</swiftbar.hideLastUpdated>

# Minimum expected speed in Mbit/s
MIN_SPEED=${ETHLINK_MIN_SPEED:-1000}

STATE_DIR="${SWIFTBAR_PLUGIN_DATA_PATH:-$HOME/Library/Caches/ethlink}"
mkdir -p "$STATE_DIR"
STATE_FILE="$STATE_DIR/state"

# Real wired Ethernet ports only (excludes Wi-Fi, Thunderbolt networking, iPhone USB)
ports=$(networksetup -listallhardwareports | awk '
  /^Hardware Port:/ { sub(/^Hardware Port: /, ""); port = $0 }
  /^Device:/ { print $2 "\t" port }
' | grep -viE $'\t(Wi-Fi|Thunderbolt)')

default_if=$(route -n get default 2>/dev/null | awk '/interface:/ { print $2 }')

# Full-tunnel VPN detection: which interface carries traffic to a public address?
# Split-tunnel VPNs (Tailscale without exit node, WireGuard for a subnet) keep this on
# the physical interface and are not flagged.
egress4=$(route -n get 1.1.1.1 2>/dev/null | awk '/interface:/ { print $2 }')
egress6=$(route -n get -inet6 2606:4700:4700::1111 2>/dev/null | awk '/interface:/ { print $2 }')
vpn_re='^(utun|ipsec|ppp|tun|tap|gpd)'
vpn_ifs=()
[[ $egress4 =~ $vpn_re ]] && vpn_ifs+=("IPv4 via $egress4")
[[ $egress6 =~ $vpn_re ]] && vpn_ifs+=("IPv6 via $egress6")
vpn_services=$(scutil --nc list 2>/dev/null | sed -nE 's/^\* \(Connected\).*"([^"]+)".*/\1/p')

speed_of() {
  # Converts e.g. "1000baseT", "100baseTX", "2500Base-T", "10Gbase-T" to Mbit/s
  local m="$1"
  if [[ $m =~ ^([0-9]+)G[Bb]ase ]]; then
    echo $(( BASH_REMATCH[1] * 1000 ))
  elif [[ $m =~ ^([0-9]+)[Bb]ase ]]; then
    echo "${BASH_REMATCH[1]}"
  fi
}

fmt_speed() {
  local s="$1"
  if (( s >= 1000 )); then
    awk -v s="$s" 'BEGIN { v = s / 1000; printf (v == int(v)) ? "%dG" : "%.1fG", v }'
  else
    echo "${s}M"
  fi
}

lines=()
degraded=()
best=0

while IFS=$'\t' read -r dev port; do
  [[ -z $dev ]] && continue
  info=$(ifconfig "$dev" 2>/dev/null) || continue
  grep -q "status: active" <<<"$info" || continue
  media=$(sed -nE 's/.*media: .*\(([^ ]+) ?(<[^>]*>)?\).*/\1/p' <<<"$info" | head -1)
  duplex=$(sed -nE 's/.*media: .*<([^>]*)>.*/\1/p' <<<"$info" | head -1)
  speed=$(speed_of "$media")
  [[ -z $speed ]] && continue
  ip=$(awk '/inet / { print $2; exit }' <<<"$info")
  (( speed > best )) && best=$speed

  route_mark=""
  [[ $dev == "$default_if" ]] && route_mark=" · default route"

  if (( speed < MIN_SPEED )) || [[ $duplex == *half* ]]; then
    degraded+=("$dev")
    lines+=("$port ($dev): $media ${duplex:+$duplex }${ip:+· $ip}$route_mark | color=red sfimage=exclamationmark.triangle.fill")
  else
    lines+=("$port ($dev): $media ${duplex:+$duplex }${ip:+· $ip}$route_mark | sfimage=checkmark.circle")
  fi
done <<<"$ports"

# Notify only when the set of degraded interfaces changes
new_state="${degraded[*]}"
old_state=$(cat "$STATE_FILE" 2>/dev/null)
if [[ $new_state != "$old_state" ]]; then
  if [[ -n $new_state ]]; then
    osascript -e "display notification \"Link below $(fmt_speed "$MIN_SPEED")bit/s on $new_state. Check cable and switch port.\" with title \"Ethernet degraded\" sound name \"Basso\"" >/dev/null 2>&1
  elif [[ -n $old_state ]]; then
    osascript -e "display notification \"All wired links are back at full speed.\" with title \"Ethernet OK\"" >/dev/null 2>&1
  fi
  printf '%s' "$new_state" >"$STATE_FILE"
fi

# Menu bar title: red for a degraded link wins, yellow for a full-tunnel VPN
vpn_on=$(( ${#vpn_ifs[@]} > 0 ))
title=""
(( ${#lines[@]} > 0 )) && title=$(fmt_speed "$best")
(( vpn_on )) && title="${title:+$title }VPN"

if (( ${#degraded[@]} > 0 )); then
  echo "$title | sfimage=cable.connector sfcolor=#FF3B30 color=#FF3B30"
elif (( vpn_on )); then
  icon=cable.connector
  (( ${#lines[@]} == 0 )) && icon=lock.shield.fill
  echo "$title | sfimage=$icon sfcolor=#FFB000 color=#FFB000"
elif (( ${#lines[@]} == 0 )); then
  echo "| sfimage=cable.connector.slash sfcolor=gray"
else
  echo "$title | sfimage=cable.connector"
fi

echo "---"
if (( ${#lines[@]} == 0 )); then
  echo "No active wired Ethernet link"
else
  printf '%s\n' "${lines[@]}"
fi
echo "Default route: ${default_if:-none} | color=gray"
echo "---"
if (( vpn_on )); then
  echo "Full-tunnel VPN active: ${vpn_ifs[*]} | color=#FFB000 sfimage=lock.shield.fill"
else
  echo "No full-tunnel VPN: public traffic via ${egress4:-none} | sfimage=lock.open"
fi
if [[ -n $vpn_services ]]; then
  echo "Connected VPN services | color=gray"
  while IFS= read -r s; do echo "--$s"; done <<<"$vpn_services"
fi
echo "---"
echo "Open Network Settings | bash=open param1=x-apple.systempreferences:com.apple.Network-Settings.extension terminal=false"
echo "Refresh | refresh=true"
