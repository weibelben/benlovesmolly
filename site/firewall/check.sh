#!/bin/sh
# Checks from inside the web container that the internet and the other site
# containers are reachable, and that this host's SSH and Immich are not on any
# of its addresses. Exits non-zero if anything is wrong.
cd "$(dirname "$0")/.." || exit 1

targets="open:api:8080 open:db:5432 open:cloudflare.com:443"
for ip in $(ip -4 -o addr show scope global | awk '{ sub("/.*", "", $4); print $4 }'); do
  targets="$targets blocked:$ip:22 blocked:$ip:2283"
done

# Probed all at once, as each blocked address takes the full timeout.
results=$(docker compose exec -T web sh -c '
  for target; do
    (
      want=${target%%:*} rest=${target#*:}
      if nc -z -w 5 "${rest%:*}" "${rest##*:}" >/dev/null 2>&1; then got=open; else got=blocked; fi
      if [ "$got" = "$want" ]; then result=ok; else result=FAIL; fi
      echo "$result: $rest is $got"
    ) &
  done
  wait' sh $targets </dev/null) || { echo "FAIL: could not run the checks in the web container"; exit 1; }

echo "$results" | sort
! echo "$results" | grep -q '^FAIL'
