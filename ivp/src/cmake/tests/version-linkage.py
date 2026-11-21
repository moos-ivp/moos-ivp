#!/usr/bin/env python3
"""Check version updates without recompilation/relinking of applications.

Additional arguments are passed to CMake (for example -DMOOS_DIR=...).
"""
import pathlib
import subprocess
import sys
import tempfile


def run(*args):
    return subprocess.check_output(args, text=True, stderr=subprocess.STDOUT)


source = pathlib.Path(__file__).resolve().parents[2]
with tempfile.TemporaryDirectory(prefix="ivp-version-linkage-") as directory:
    build = pathlib.Path(directory)
    configure = [
        "cmake", "-S", str(source), "-B", str(build),
        "-DIVP_BUILD_GUI_CODE=OFF",
        f"-DIVP_LIB_DIRECTORY={build / 'lib'}",
        f"-DIVP_INC_DIRECTORY={build / 'include'}",
        f"-DIVP_BIN_DIRECTORY={build / 'bin'}",
        *sys.argv[1:],
    ]
    command = ["cmake", "--build", str(build), "--target",
               "alogscan", "pHelmIvP", "--parallel", "4"]
    try:
        run(*configure, "-DIVP_VERSION_OVERRIDE=linkage-test-a")
        run(*command)
        applications = [build / "bin" / name
                        for name in ("alogscan", "pHelmIvP")]
        for application in applications:
            assert "linkage-test-a" in run(str(application), "--version")

        # Every object except the one containing metadata must stay untouched.
        unchanged = applications + list((build / "lib").glob("*.a"))
        unchanged += [p for p in build.rglob("*.o")
                      if p.name != "ReleaseVersion.cpp.o"]
        stamps = {p: p.stat().st_mtime_ns for p in unchanged}
        metadata = next(build.rglob("ReleaseVersion.cpp.o"))
        metadata_stamp = metadata.stat().st_mtime_ns

        run(*configure, "-DIVP_VERSION_OVERRIDE=linkage-test-b")
        run(*command)
        assert metadata.stat().st_mtime_ns != metadata_stamp
        assert all(p.stat().st_mtime_ns == stamp for p, stamp in stamps.items())
        for application in applications:
            assert "linkage-test-b" in run(str(application), "--version")

        # The always-run Git check must also leave a no-op build unchanged.
        metadata_stamp = metadata.stat().st_mtime_ns
        run(*command)
        assert metadata.stat().st_mtime_ns == metadata_stamp
        assert all(p.stat().st_mtime_ns == stamp for p, stamp in stamps.items())
    except subprocess.CalledProcessError as error:
        print(error.output, file=sys.stderr)
        raise

print("Version linkage test passed (two applications, version change, no-op).")
