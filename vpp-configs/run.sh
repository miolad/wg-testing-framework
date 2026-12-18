#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 1 ]]; then
	echo "Usage: $0 N" >&2
	exit 1
fi

if ! [[ $1 =~ ^[0-9]+$ ]]; then
	echo "N must be a non-negative integer" >&2
	exit 1
fi

count=$1
V=/home/miolad/wg-testing-framework/vpp/build-root/install-vpp-native/vpp/bin/vppctl

keys3=(wFQdS+vWFg5YOSH/DcErqXRd0pUk8Te1K86Yc487VnY= qBy+W/DZKEueBwM8sayiU06v8QTzKInOKB6e4vgkoH0= cFVgn+Rm/5FhEfomwlJ7LgrV90xITaJky1ptTT9ivmc= sNfjzZuHgCIKVRXSlq17y3Wg1Jk2i2kX/Fyj4eyIHUI= EKcxYsk/QTLcTExqZVsW3s99GuAYjmEJK8afIax2X04= EIVzTYAIpNMriQKxFhgxt1jV9gSsWvARGT5Fiym2U00= eNoBpD26uzAA69NHEqrkVBkUEIeHijEULjF8kUEoKUs= WMRPammWixDNiohSdqAjA77Nis3XEetKxNFh4X5X43s= MApyKy4+/DjkFpyPP9qURCem4/3ahoaGLNSgUw/TU10= AA5CVu+9J+IEXy/w/RU+8Lt/7hwbgNJ1F/acQcUD4Hs= mE95dKFJGBH55OicUlctTK004YD99dZfN5vw5gGn1Ww= WBNEfyKgCWkfNAojFxkAZl+Y7CWOtT4uCm9Mp44Kklo= MEgfKqSqMYwgkq+IyFtFmWHzSWnVx7Q5YscJCxYAyGM= uCCsPjrt6hTRpimp+B/JEPMpzrKyk5yQlDY5MH1heV8= mPxYn3u+Q41Jdn83yda2abWkL/FZvGnEEHseAtD91nA= yDoe+99MMflrddVRfERzWZKBa4KukO+mr3S3Iv2pkVQ= oOJv9mhNJojnDkZBnpw5s8qN5gtrSjHe1W4ZftaxVHY= ACFsHi2lYnDCshDqZ26GtsJCVhGRr4JpCYm0bypYKn4= YL96l2WAmhRFDh2SUNlTwhvPlBbkart5fPWorNCMT3s= 0A3I0hehyayEj/Xv3nanE/dTrZtNUDNfbVDsuYdZNnA= uEwVaf9xmAR8NCeYF0LkLw65olrxsMue+iM0tr7UoF4= YEBgX74e0FYtv65SNmOipBUXweALcdiCZ+tGVrt6/mg= kHSHFcjlap6pQkr6GFPOXmeSMxByZxpCyeE9BV3NAnI= mOzXZOmQBCrDPUuGK0FOSVUiSOaj+/RlRSrqUzZp/l4= 8LyQUdp6DJMM0va+n+1fSegMKhMm5GQLYWJfkWRQF1M= KGD0yEy/77gG4T/SL7IxXR8STc66/4Jmyysgq51wCFA= aCrhIl3D/q1niDk3SJC093tv7k+mav4yOKZ1QeReJGU= eKrMi1Muz3sWuAMC5oqfS14C/PUODQYyLCVImSeEvn8= +N6FgBXAeTLOwSguX4muN8UqIO3BNC7R3Mt50PQs2HQ= +ImxQv7mxAen/GgtggNY3L9dW5AayuTpEwZnWpukOnk= QE4S9t98ECUlC7cY8jgnKkDbJWvUUiBAq6TolZJA0kI= sJuD1OVIVUX+Z5WQvU7GnjzOH0tshZFTw1KbglLtzEo= gLiQWU+pNCGlGS/yh9M8YysSJYmp5ZvbgnvtrRBli2E= sBvzBgoI1UkUaiVBaMUosJCjs5Dmo1Ak+j3H+g1uKmQ= UDo6e2z8nspCOv8iAMPxjyT88MQ3Gk2D7l+8pSeq2GU= 4LDKjWPzG6CpYWVHC74v3zHFju1t+Ofx7/7ivGLlk3c= IFC2faEA7/Nk9kcHQ8qqbBgsr2F4/3DSuN8ZQCvr7Vg= UFCk+kzoqeF82yq3p4wi4Bhk/TWTra1uU4I75EUJnHs= qIxqmAtW5onuI0iLe2Ji2XGTiHwWGpwRzBntU8NWXnM= WCGTPmnO1QY3kay6BL/V5k7BAhRd2NYEy5JdUL6vFn8= cAOV0Mv0JLPDJ/xDcoODlYpvpirrprTw6Exv9DNndnY= kN7Tm8+lgmpY6UZ5Bb589cw+9K6E6oJQa38RtkRRoFY= INJUFfoajR7MVhijH2jhZ1Ircp9vYMgk1tOMaV/Vp3U= 0CmeDLSHshMAb5Z6hUXO+UIRo9i5g5sJPDQBnR5M/HY= SAtX6hgIC/3yJdtskIzlTC0/GC9KCv8W9WE4xkb7+00= GMTUQLxvqYSH9KSBEI9p2GKT3dxY1Vapfpv3LbOZaXw= UN4D0hvTn0WehDAN7WOMPZoMhPpCzXwSQRhLTPha2X4= CAViVniRiKQj0DoMseZXGoT6o/2wJTpZAKO+FDUvhkE= yLBIBFO0RFEzdiJ/SIuAq7fqBJuivABP8nB5y+t/9nk= GCGZEwVhf9i2WRNfAd0wFAkF39VHB1U44mQHYp41PV8= yBL7Ta3sTLgvSjixAY9B9JTFi+eugs9WKfb6UbNoZWo= cFFR3nX9b3nS5QM1GHBFnPj0N1Tu2d6He65WpVEbznk= eIR58x2jJ4WrWnzXh3aJS3JOTJINMrqk2qUpGDOXBGw= WEczUx364xUcqR+YokblPmUaCTryvIC9J6mmbRkelmU= 6BV/OskRG/+5vGcGIv3Vi4SU2ktr64wrlT/rHawZhEM= uB1pzFiG6zI/xHPTvXJ1vCcd2HpjZHPe95pku/7M+FM= MGCGjkg/9QoVgFcfBJ77NC54DVXk2rEKDMHqplhKNkI= wIL4bbGN4TO8fJWm5xbwgupck/4UObL7eUTe2xETKmE= gOspW4FlnLOzeVzUwZstoM6dJApksO40U3ju9f9A2GM= eBPcPaaZYeKDbDO/BTo2/tXI7mIvu/YZI68jOpd8oW4= yGxkYbNw4gWajgKwCXxzfvqVS97RIMM01tHhkoY+HFA= QFx1Jcw+S11AGCH0nJ6DRa67cfh8O/vEesV1FN7VpHg= sPOB84D7rO6mYZZvo0vBKu3j3q8enpT+aBCjzFrLpEI= YKstjKOOmUNkYPMwb/c+wihCpdh3v0NtiNewnlnxqU8=)
keys7=(yChImod0BAjwRbEOXEBHUBTNrF/1NizKJdR7j0ckk2w= AKmRSn5DPx6hwMXMusdvolIflKI7mMeqxSWofpThzVA= ELqKjzugqJv0zxhD2URv0+I12TISd2VEeLDhE9v662Q= cJ7AVgJ0Sa0bAZiS6xhd6IMinnyTV6/9f/Yae5EYlEQ= eBMtwkzHneUgoMWQfsPTpLw9wabp8Y1S6zHrDL+fdlg= +KxFBqe2NrnJcNNMu1L/GWcplAKAR8ElgqpwdKU0Tls= WBG4P2MF/ETY7BmPHnXjhc6pPJOEhP1ekomPm1N1F1I= wKHQQLvS/pITkSR8tqWKQsHvNvGN0xfXP04pYdVueU4= AKvMdoWu0/TmE581S1Yj7TUJFwuhpQIYsZwOp/df310= wKv3UwOD0JnlGZejGZ+pjbeakiJDlVtskEM7Y72Z4mo= AEnrXs+vLX5/2kLQDVzExqbc5+5QeyNmK56LfKedJGQ= WBqlKYsRUkPgh5Xvc8CSNXa5flZeL6f8RG8uj1totUc= OBcdX05QLd56Q4jbme25d8rMfwqZXrpoepPng+KRO3E= cP6df4g7REz+K9S1XtUZz/9VVqO/xPqge8fS+/1/sno= EMlcm4it6TRwWbax6ELHCZZWMDRpwwF0hzzNi7fAl1o= cP5mY0CbF/auHo377pp+p/0nQDy4lW+5S7Q0i89fzGw= MPpfQ3cSiToe1aEr08dxD8W+NAyPir6s2YmhREHb8lY= KNO9FVPqu0/AmrDCnsR8bAwBHHBthJkRdp7PaQsj/Vo= kAjdK/+q+XWNQpLGx0MVGGdG2cFVLXfC1Z4G+Yj6ukw= 2DkIM2qim60P2gXkX23lruFbqsD7ehiYuAlzFvtc620= IDJuM5R1IkHX5NTMXm+F4Xtm3TQoA3KMq1aWx8LDunQ= aLw3SCPgRvGb1bDqQfhwAmzdXF8juCK0iN/tRtmAGEI= 4BPDufw/ujL9Lx09zjL7V0FKI+nL3Jm8XCH4I6a4cnY= 4EJzsSiDdxe9kHM/J9/XVl+r9359PBkXgEIB+Psp3HI= GKJNEHpoiINYwCENe2Q+DIWBoGXZ63oSChiyfaAIoGc= aDAqETEcO7CpwnvHGAAKkUbfMeHwqT2D2z1qbziRFFE= eGD3qBVOOL+DA3uhmnSXdijEze+vxrlDN0H7yYA+ZUw= YLJpG9DiJa05WOoArTYhY5LpAuzJHxU6JQRDZR4eD2g= 6HneHeLpkiXXOtfdoXOAlKlmESvC06cri0nKgCuc/kk= QP0n5F3YipRJYV11jj35u8lzqMlQNrpjvUzqL/ZCwFU= GHQ/6N5ue+0FPkB6dxQrS7/d6EpMFUA/dM1M7k4meGI= mM1iOaccBR3hTUwwilUcxsB18u6RFGKirQ16pkWwhkk= SPtDCIKStH2mKjVd0GeqvXksX3twaP9y74jxKzgvh20= OHjcobEBPq5ruMA+7IKPamBsOYqM5dVoDoGYr3xFD3U= MD2WQBtSF6yBddGB3zklswmGmnaVhLBIpj3uLnCB+Uo= GJmf8sG/In6Fh3nbiHzOIgWDX2jSz9jz9Nk/BTCC2Hw= 8AB0BbUepdk3Mi4LEr1cXt7dudALx84mq7v1L1CUZF0= sG0WzQhtaaTkvST4fjbBtatW+sJRuJEUUv/dAf8pX3g= 8MQBPmpx1G+Xwc9k3uNri/PchK3H7QSxnc59zqXEKms= EEl/lQKrsJpTKWt+rkK/d6wzqsU17s+E4Yw6flLVGEE= SMp1EmuMqC7gsJiR8QAwol3KGI7SoYsCHe/uz0hVy20= aDUHJhANsFj2c7lZr6mmX5GUIPtPLModoovvy9UzKGs= KKmm1CdpIes0cHIxNWqsxWcfNbhzMOBXTpo3oxvPF3Y= 8GE64hX5aSu1A6tWn2ycCx3+MJCmivLqjbuZIlMUn2A= kI00V92a5/BeDBH4E4TpEn5mFiZxuYwcRYHiUxTgD10= uNIxPaWk2X5ZxVpLXAYgsZtMPHRM5RzHsjuCgHmAPmw= AFMqeU0COqRIvbSGl7gYG/oZI6Sk4ApTZSzGuoqyrFU= CC/J2r1IBmZHAeDDj5OuztHm838YBdVzn3pC07B7j2w= IJo5WtRcpBGu64PO1//4+xQfPMS7RIBMRkXQ93AgLGQ= EGbqARUi0J9//TsYyL1eFYVK8ExyJ/ajXq9g4jhxJUE= 6DNfV/13SKoB3bc8xgZu76Z3+XS5W+dHGz9Oien+cXY= EJb3tB4U4zQJrBlC20SBEO6/0P6NPQc4sxcnERKo1nc= oL0FEGNvqo1zW9V4xk2YXwhX30jrif62X/H3cQ11o0M= GKfLZTEETwjcbrHjt5lWlwVR+pc4EPvJGSSYznDItVU= 0DA0hIzEfWrpzCOYvk7C7A/Fe2eWKQAgG3mvXEr7bFY= 4AJtbhAxEZDIex6BMtAG4B0GSSYkJil0nBhe1x7akGk= EMWtDD9RHsOL5Zfxr1TBT7XVuCvi4By2sukN/i9aPnk= wBRv+EovtCABm+pdLAxQD6EJeqgzghYe/JPI0C9kR1k= gLnxZOcCGAeVmyrzFP6imuqBeGeoDji06UNzNeBma0g= 4BYv683etM0Uhj+AitIz0GLpInTHl02w0JLL+rBqdEE= yFm7g26zIVvcNhg7d0gjqqCIKIYo57XgHuFs8jSnqEk= kD988wuiM3wLJMrW21V4EkEMQz+Njd1iUaqaWfZczG8= aHL/5KMrmkeK75eOJ4+BJFkE3XaYHlZOC5d4ungZnHQ= 4PIWsduUarqtq9q3XJvqV41S8K7Cqb8sYfVKhB/XF0k=)

# Kill all previous VPP instances
killall vpp_main || true

# Start all VPP instances in the background
for ((i=0; i<count; i++)); do
    STARTUP_CONF="/home/miolad/wg-testing-framework/vpp-multitunnel-configs/configs/startup${i}.conf" make -C /home/miolad/wg-testing-framework/vpp run-release
    sleep 1
    # STARTUP_CONF="/home/miolad/wg-testing-framework/vpp-multitunnel-configs/configs/startup${i}.conf" make -C /home/miolad/wg-testing-framework/vpp run
done

sleep 5

echo "VPP instances started. Configuring..."

# Configure the wg instances
for ((i=0; i<count; i++)); do
    echo "Configuring WG instance $i..."
    echo "WG CLI socket: /run/vpp/cli$((i + 1)).sock"

    peer_pubkey=$(echo ${keys3[i]} | wg pubkey)

    $V -s /run/vpp/cli$((i + 1)).sock set int state ethext up
    $V -s /run/vpp/cli$((i + 1)).sock set int state ethint up
    $V -s /run/vpp/cli$((i + 1)).sock set int ip address ethext 10.${i}.0.7/24
    $V -s /run/vpp/cli$((i + 1)).sock set int ip address ethint 10.${i}.3.2/24
    $V -s /run/vpp/cli$((i + 1)).sock set ip neighbor ethint 10.${i}.3.1 1a:16:ed:6f:2e:00 static
    $V -s /run/vpp/cli$((i + 1)).sock set ip neighbor ethext 10.${i}.0.3 40:a6:b7:c7:c9:48 static

    $V -s /run/vpp/cli$((i + 1)).sock wireguard create listen-port $((51820 + i)) private-key ${keys7[i]} src 10.${i}.0.7
    $V -s /run/vpp/cli$((i + 1)).sock set int state wg0 up
    $V -s /run/vpp/cli$((i + 1)).sock set int ip address wg0 10.${i}.1.7/24
    $V -s /run/vpp/cli$((i + 1)).sock wireguard peer add wg0 public-key ${peer_pubkey} endpoint 10.${i}.0.3 allowed-ip 10.${i}.1.0/24 allowed-ip 10.0.4.0/24 dst-port $((51820 + i))
    $V -s /run/vpp/cli$((i + 1)).sock ip route add 10.${i}.1.3/32 via 10.${i}.1.7 wg0
    $V -s /run/vpp/cli$((i + 1)).sock ip route add 10.0.4.1/32 via 10.${i}.1.7 wg0
    $V -s /run/vpp/cli$((i + 1)).sock ip route add 10.0.4.2/32 via 10.${i}.3.1 ethint

    $V -s /run/vpp/cli$((i + 1)).sock set wireguard async mode on
done
