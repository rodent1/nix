set -l tmpdir (mktemp -d); or return 1
cd $tmpdir; or return 1
echo $tmpdir
