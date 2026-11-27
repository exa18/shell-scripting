#!/usr/bin/env bash
echo "Performing UPDATE..."
echo
echo "... Update"
pkg update -y
echo "... Upgrade"
pkg upgrade -y
echo "... Autoremove"
apt autoremove -y
echo "... Autoclean"
pkg autoclean -y
echo
echo "... Purge residual configs"
dpkg -l | grep '^rc' | awk '{print $2}' | xargs -r dpkg --purge

echo "DONE."