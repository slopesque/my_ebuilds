# How to create an ebuild

## Add a new package

Add a directory at `category/package`. Ex: `gui-misc/hypryaml`

## Add a new ebuild

Ebuilds define how to build a package for a specific version. You can define
2 types of ebuilds :

- **Version-specific ebuild:** `package-1.0.ebuild`
- **Latest version ebuild:** `package-9999.ebuild`

## Write an ebuild

Modern ebuilds typically related on premade templates, so in practice you
don't need to specify as many things as one may expect at first.

There are templates for many, many different workflow types (`cargo`,
`cmake`...). One can use a specific template using the `inherit` keyword.

If you don't use a specific workflow or you need to define project-specific
setup instructions,

Once you're done with it, you can set the following parameters to define where
to fetch the codebase from along with some metadata :

- `DESCRIPTION`: Description of the package
- `DOCS`: Documentation files (**inside** the archive). Shoudl be set as a list
of strings
- `EAPI`: ebuild version to use for the file. Should be set to `8`.
- `HOMEPAGE`: URL of the project homepage
- `LICENSE`: License of the project (MIT, GNUv3...)
- `SRC_URI`: URI from which to retrieve the archive. It should be an archive
URL (directly pulling from Git requires extra steps)
- `SLOT`: User-defined slot name of the package. Set to anything other than O
if you want several versions of the package to live together and be selected
using `eselect`
- `BDEPEND`: **Build** dependencies of the package. See more below
- `RDEPEND`: **Runtime** dependencies of the package. See more below

As opposed to `DOCS`, dependencies should be specified using a multi-line
string. Packages are specified by a `category/package` format, and a minimum
version for a package may be specified using the indicator sign (`>`, `>=`,
`<`, ...) followed by specifically `:=`.

## Finishing an ebuild

Every ebuild needs a Manifest. However, like all hashes, you don't have to
write it by yourself.

Once both the repository and the ebuild is ready, you can use the
`ebuild manifest` command to generate a hash and add it to the package MANIFEST
entries (all versions are referenced inside the same MANIFEST)

## Testing a ebuild

Just use the `ebuild` command. Make sure to run this from the repository root
and that the repository has the minimum needed metadata.
