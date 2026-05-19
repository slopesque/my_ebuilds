# My eBuilds

This is a Git repository containing Gentoo ebuilds for programs I have written.
Because I'm tired to package my apps by hand or using Nix everytime I want to
deploy it on my machines. xd

## Installation

### Manual

Save this to your system's local repositories using a new `.conf` file :

```
# /etc/portage/repos.conf/my-ebuilds.conf
[my-ebuilds]
location = /var/db/repos/my-ebuilds
sync-type = git
sync-uri = https://github.com/mccreemainwoody/my-ebuilds.git
```

Then, synchronize your repositories :

```
emaint --sync my-ebuilds
```
