#!/bin/bash
ZADANIE_1

echo -n  ‘’ Password sa: ‘’
read -s   SA_PASS

mysql -u sa -p“$SA_PASS”<<SQL
CREATE DATABASE IF NOT EXISTS BD;
USE BD;
CREATE TABLE IF NOT EXISTS Users(
id INT PRIMARY KEY AUTO_INCREMENT,
username CHAR(6),
password CHAR(6)
);
SQL

for i in $(seq 1 10);  do
USER=“user$i” 
BD=“BD$i”
PASSWORD=$(tr -dc ‘A-Za-z0-9’ </dev/urandom | head -c 5)

mysql -u sa -p“$SA_PASS”<<SQL
CREATE USER IF NOT EXISTS ‘$USER’@‘%’ IDENTIFIED BY ‘$PASSWORD’;
CREATE DATABASE IF NOT EXISTS $DB;
GRANT ALL PRIVILEGES ON $DB.* TO ‘$USER’@‘%’;
INSERT INTO BD.Users (username, password) VALUES (‘$USER’, ‘$PASSWORD’);
SQL
done

ZADANIE_2
mysql -u sa -p <<SQL
UPDATE BD.Users
set password  =  AES_ENCRYPT(password, ‘secretkey’);
SQL


mysql -u sa -p <<SQL
SELECT username,  AES_DECRYPT(password, ‘secretkey’) FROM BD.Users;
SQL


ZADANIE_3

mysqldump -u root - -databases BD > /srv/samba/share/backup.sql

mysql -u root  <  /srv/samba/share/backup.sql
