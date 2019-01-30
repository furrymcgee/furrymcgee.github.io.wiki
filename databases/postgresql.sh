# https://elephant-shed.io/doc/chapter/installation.html

# Install tools
apt-get install curl ca-certificates apt-transport-https

# Use official PostgreSQL repo, apt.postgresql.org
cat \
<<-'APT' \
> /etc/apt/sources.list.d/pgdg.list \

	deb http://apt.postgresql.org/pub/repos/apt/ stretch-pgdg main
	deb http://apt.postgresql.org/pub/repos/apt/ buster-pgdg main
APT
curl https://www.postgresql.org/media/keys/ACCC4CF8.asc | sudo apt-key add -

# Use credativ repo, packages.credativ.com
cat \
> /etc/apt/sources.list.d/elephant-shed.list \
<<-'APT' \

	deb https://packages.credativ.com/public/postgresql/ stretch-stable main
	deb https://packages.credativ.com/public/postgresql/ stretch-test main
APT

curl https://packages.credativ.com/public/postgresql/aptly.key |
sudo apt-key add -

# Install elephant-shed
apt-get update
apt-get install elephant-shed

# Choose desired PostgreSQL versions to install
apt-get install postgresql-10

# Every user in the group "elephant-shed" is allowed to login at the portal
# Add all needed users to this group
adduser postgres elephant-shed

