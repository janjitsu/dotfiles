# startup - enable remote access
#
sudo systemctl enable sshd
sudo systemctl enable cockpit.socket
sudo systemctl start cockpit.socket
sudo firewall-cmd --add-service=cockpit --permanent
sudo firewall-cmd --reload
