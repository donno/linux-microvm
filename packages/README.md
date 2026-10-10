packages
========

Exploring the idea of using Alpine Package Keeper (APK) as the package format
and manager for my distribution. In theory it might be able to replace the
indviduals files written out by create-bb-initframfs.sh and provide a way.

**Disclaimer**: This likely won't go very far as I simply don't have the
time to build this out.

Details
-------
Packages are built using [melange](0) by Chainguard. The original idea was
to use `abuild` and a `APKBUILD` but this tooling seemed bit easier to get
going. It also supports generating packages for multiple architectures.

Avaliable packages
------------------
* [dropbear](1) by Matt Johnston


Alternative
-----------
The alternative option is to use distribute artifacts (executables) across
OCI Registries using [ORAS](https://oras.land/). This may be a promising
first step for the single file binaries such as kernel, busybox and
dropbear.

[0]: https://github.com/chainguard-dev/melange
[1]: https://matt.ucc.asn.au/dropbear/dropbear.html

