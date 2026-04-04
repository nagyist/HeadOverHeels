#!/bin/sh

[ -d ./m4 ] || mkdir m4
[ -f ./configure -a -f source/Makefile.in ] || autoreconf -f -i

installPrefix="/game"
brewDir="/opt/homebrew/Cellar"

# M1 Mac libraries (active versions)
a5path="${brewDir}/allegro/5.2.11.3"
libogg_path="${brewDir}/libogg/1.3.6"
libpng_path="${brewDir}/libpng/1.6.56"
libvorbis_path="${brewDir}/libvorbis/1.3.7"
tinyxml2_path="${brewDir}/tinyxml2/11.0.0"
zlib_path="${brewDir}/zlib/1.3.1"

# Use Apple Clang (M1 native)
export CC="/usr/bin/clang"
export CXX="/usr/bin/clang++"


if [ ! -f source/Makefile ]
then
        LDFLAGS="-headerpad_max_install_names -L${a5path}/lib -L${libogg_path}/lib -L${libpng_path}/lib -L${libvorbis_path}/lib -L${tinyxml2_path}/lib -L${zlib_path}/lib" \
        CPPFLAGS="-I${zlib_path}/include -I${libpng_path}/include -I${libogg_path}/include -I${libvorbis_path}/include -I${tinyxml2_path}/include -I${a5path}/include" \
        ./configure --prefix=${installPrefix} --enable-debug --with-allegro5 # --with-allegro4
fi

installPath=`pwd`/headoverheelsroot
rm -rf "${installPath}"

makeCOptions="-Wextra -Werror" # ="-Wall -Werror"

time make -j2 CFLAGS="${makeCOptions}" CXXFLAGS="${makeCOptions}" && echo && make install DESTDIR="${installPath}"

rm -f source/headoverheels

headoverheelsbin="${installPath}${installPrefix}"/bin/headoverheels
if [ -f "${headoverheelsbin}" ]
then
        otool -L "${headoverheelsbin}"

        games="/Applications/Games"
        mkdir -p "${games}"
        rm -r -f "${games}"/Head\ over\ Heels.app
        cp -r extras/Head\ over\ Heels.app "${games}"/
        mkdir -p "${games}"/Head\ over\ Heels.app/Contents/MacOS/
        mkdir -p "${games}"/Head\ over\ Heels.app/Contents/Resources/
        cp headoverheelsroot/game/bin/headoverheels "${games}"/Head\ over\ Heels.app/Contents/MacOS/
        cp -r headoverheelsroot/game/share/headoverheels/* "${games}"/Head\ over\ Heels.app/Contents/Resources/

        if [ -x "$( command -v haxelib )" ]; then
                cd source
                rm -r -f obj
                haxelib run hxcpp hxcpp-build.xml
                [ -f headoverheels ] && mv headoverheels "${installPath}${installPrefix}"/bin/headoverheels.allegro4
                cd ..
        fi
fi
