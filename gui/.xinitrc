#!/bin/sh

userresources=$HOME/.Xresources
usermodmap=$HOME/.Xmodmap
sysresources=/etc/X11/xinit/Xresources
sysmodmap=/etc/X11/xinit/Xmodmap
scim=/usr/bin/scim
ibus=/usr/bin/ibus-daemon
gpgagent=/usr/bin/gpg-agent

# merge in defaults and keymaps

if [ -f $sysresources ]; then
    xrdb -merge $sysresources
fi

if [ -f $sysmodmap ]; then
    xmodmap $sysmodmap
fi

if [ -f "$userresources" ]; then
    xrdb -merge "$userresources"
fi

if [ -f "$usermodmap" ]; then
    xmodmap "$usermodmap"
fi

# start ibus for all users
# if [ -f $ibus ]; then
# 	export XMODIFIERS="@im=ibus"
# 	export GTK_IM_MODULE="ibus"
# 	export QT_IM_MODULE="xim"
# 	ibus-daemon -d -x
# # start scim for all users
# elif [ -f $scim ]; then
# 	export XMODIFIERS=@im=SCIM
# 	export GTK_IM_MODULE=scim
# 	export QT_IM_MODULE=scim
# 	scim -d
# fi

# start gpg pinentry for all users
if [ -f $gpgpagent ]; then
	eval "$(gpg-agent --daemon)"
fi

# start some nice programs
if [ -n "`/etc/X11/chooser.sh`" ]; then
	command="`/etc/X11/chooser.sh`"
else
	command="XTERM -geometry 80x66+0+0 -name login"
	failsafe="yes"
fi

if [ -d /etc/X11/xinit/xinitrc.d ] ; then
	for f in /etc/X11/xinit/xinitrc.d/* ; do
		[ -x "$f" ] && . "$f"
	done
	unset f
fi

# Start GNOME Keyring
#eval $(/usr/bin/gnome-keyring-daemon --start --components=gpg,pkcs11,secrets,ssh)
#
# # You probably need to do this too:
#export GPG_AGENT_INFO GNOME_KEYRING_CONTROL GNOME_KEYRING_PID SSH_AUTH_SOCK

#eval $(/usr/bin/gnome-keyring-daemon --start --components=gpg,pkcs11,secrets,ssh)
#export $(gnome-keyring-daemon --start --components=pkcs11,secrets,ssh,gpg)
#dbus-update-activation-environment --systemd DISPLAY
if [ -z "$DBUS_SESSION_BUS_ADDRESS" ]; then
    eval $(dbus-launch --sh-syntax --exit-with-session)
fi

export XDG_SESSION_TYPE=x11
unset WAYLAND_DISPLAY
if [ $failsafe = "yes" ]; then
	#xscreensaver -no-splash &
	#firefox &
	#xcompmgr &
	#exec startplasma-x11
	#exec dbus-launch lxde-session
	#exec dbus-launch awesome
	#exec dbus-launch i3
	#exec dbus-launch gnome-session
	xbindkeys
	setxkbmap -layout us -variant intl
	autorandr --change
	sleep 0.5
	exec dbus-run-session wmaker
fi
exec $command
