# My eBuilds

This is a Git repository containing Gentoo ebuilds for programs I have written.
Because I'm tired to package my apps by hand or using Nix everytime I want to
deploy them on my machines. xd

Sometimes I also add there custom ebuilds I've written for other packages, if
they're not available on Gentoo or if the public ebuild doesn't suit what I
want.

## Installation

### eselect-repository

If you have the `eselect-repository` package on your Gentoo machine, you can
use it to conveniently add and remove this overlay to/from your local
configuration.

```sh
eselect repository add my_ebuilds git https://github.com/slopesque/my_ebuilds.git
emaint sync --repo my_ebuilds
```

### Manual

Save this to your machine's local Portage overlays using a new `.conf` file:

```
# /etc/portage/repos.conf/my-ebuilds.conf
[my_ebuilds]
location = /var/db/repos/my_ebuilds
sync-type = git
sync-uri = https://github.com/slopesque/my_ebuilds.git
```

Then, synchronize the overlay:

```
emaint sync --repo my_ebuilds
```

## Disclaimers

As aligned with the [license](./LICENSE), I can't guarantee the ebuilds will
specifically match your own needs for a specific package. I usually write or
modify them to make them mostly tunable, but I can't specifically think about
all the possible use cases.

Even so, feel free to reuse my repository and its files for your own ebuilds.
And if the way a software is packaged here is already good for you, then you
can use it to install the package on your machine that way. :)

For now I didn't rely on any LLM for any ebuild written in this repo. If that
were to change one day, I'll make sure to change this line.
