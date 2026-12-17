# clean and install necessary package
sudo apt purge --auto-remove fprintd libfprint-2-2
sudo apt -y install meson cmake git libglib2.0-dev libgusb-dev libgirepository1.0-dev libcairo2-dev libnss3-dev libgudev-1.0-dev libopencv-dev doctest-dev gtk-doc-tools

# build and install
mkdir /tmp/build_libfprint
cd /tmp/build_libfprint || exit
git clone https://github.com/yuvytung/libfprint-CS9711.git
meson libfprint-CS9711 libfprint-CS9711/_build -Ddrivers=cs9711 -Dudev_rules=disabled -Dudev_hwdb=disabled 
sudo ninja -C libfprint-CS9711/_build install


echo 'SUBSYSTEM=="usb", ATTRS{idVendor}=="2541", ATTRS{idProduct}=="0236", MODE="0666"' | sudo tee /etc/udev/rules.d/50-CS9711Fingprint.rules > /dev/null
echo '[Install]
WantedBy=multi-user.target
' | sudo tee -a /usr/lib/systemd/system/fprintd.service > /dev/null
sudo apt install fprintd libpam-fprintd
sudo systemctl enable fprintd.service
sudo systemctl restart fprintd.service

# clean build package
sudo apt remove --purge -y meson cmake libglib2.0-dev libgusb-dev libgirepository1.0-dev libcairo2-dev libnss3-dev libgudev-1.0-dev libopencv-dev doctest-dev gtk-doc-tools
sudo apt autoremove -y
sudo rm -rf /tmp/build_libfprint

# update
sudo pam-auth-update
fprintd-enroll -f right-thumb
