[Interface]
Address = 10.8.0.1/24
ListenPort = 51820
PrivateKey = @PRIVATE_KEY@
# forward: everything coming from the VPN; from the internet only replies
PostUp = sysctl -w net.ipv4.ip_forward=1
PostUp = iptables -A FORWARD -i %i -j ACCEPT
PostUp = iptables -A FORWARD -i @WAN@ -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
PostUp = iptables -A FORWARD -i @WAN@ -o %i -j DROP
PostUp = iptables -t nat -A POSTROUTING -o @WAN@ -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT
PostDown = iptables -D FORWARD -i @WAN@ -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
PostDown = iptables -D FORWARD -i @WAN@ -o %i -j DROP
PostDown = iptables -t nat -D POSTROUTING -o @WAN@ -j MASQUERADE

# aegis (LAN gateway)
[Peer]
PublicKey = E/UjJqdJHUbWmxvBSsRt8spis48lxgFlJEBwmYy+ND0=
AllowedIPs = 10.8.0.2/32, 192.168.1.200/32

# Mac
[Peer]
PublicKey = kp5H4J+9jTVXzYpxu+YJeGvlI9P5Nu7ZDlaaG14h93s=
AllowedIPs = 10.8.0.3/32

# iPhone
[Peer]
PublicKey = HYn5n/d7SlNgQG57ulQT4xZYueE7ugdBf8TnzTQILCk=
AllowedIPs = 10.8.0.4/32

[Peer]
# keraunos (backup LAN gateway)
PublicKey = V6BrzqcgICGyv7yE7UyLQuw9a0eYoputBIMzs8bE5BE=
AllowedIPs = 10.8.0.10/32

[Peer]
# harpe
PublicKey = JsZe7ICkKGdCoKYy6YyouAt4hZuW7LOLWu+3JQOHtHE=
AllowedIPs = 10.8.0.12/32

[Peer]
# bident
PublicKey = +upbh0Iq1fT9YEEdvv0/Iwl2MInIJfVqaHyp/di3QGo=
AllowedIPs = 10.8.0.11/32

[Peer]
# xiphos (OptiPlex)
PublicKey = tW6PDVVMG/IvMaE19iz+zSBxSCIbFMAB60hywR2srR4=
AllowedIPs = 10.8.0.13/32

[Peer]
# doru (OptiPlex)
PublicKey = WTdATzX5RgM6zPQG32DYX5CFdJPeNmI7WlyV+crAgAM=
AllowedIPs = 10.8.0.14/32

[Peer]
# labrys (OptiPlex)
PublicKey = lOpqQDF7qp8xpCybsE1dnrJ6Vi6RRAbO39ijuBxHsXg=
AllowedIPs = 10.8.0.15/32
