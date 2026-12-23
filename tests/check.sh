#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
archive=$(realpath "${1:?SDK archive required}")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/sdk" "$work/empty" "$work/feed" "$work/build" "$work/consumer"
cp "$archive" "$work/sdk.tar.gz"
echo "04194d97c08e371b9a91fa0617ad23dc6b228d3f7c776201c01af1433d569f95f3f30c88c6617c3bbc70f54eb8b4c4333a8b02bdb3ec80fb684dce54e2a37da5  $work/sdk.tar.gz" | sha512sum -c
tar -xzf "$work/sdk.tar.gz" -C "$work/sdk"
cd "$work/sdk"
echo "cfc21f5e8bd655ae997eec916138b707b1d290b83272c02a95c9f821b8c87310  LICENSE.txt" | sha256sum -c
echo "a23b002c46aefb09cc66525318ccb6db0023f1cee96c35918a13bdb0242b6896  ThirdPartyNotices.txt" | sha256sum -c
dotnet() { env -i HOME="$work" PATH=/usr/bin:/bin DOTNET_ROOT="$work/sdk" DOTNET_CLI_HOME="$work" NUGET_PACKAGES="$work/cache" DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_CLI_WORKLOAD_UPDATE_NOTIFY_DISABLE=1 "$work/sdk/dotnet" "$@"; }
test "$(dotnet --version)" = 10.0.405
# Exercise both formats against an empty source before the independent probes.
(
  cd "$root"
  printf '<configuration><packageSources><clear/></packageSources></configuration>' > "$work/offline.config"
  for solution in Azesp.Attributes.sln Azesp.Attributes.slnx; do
    dotnet restore "$solution" -p:OfflineProof=true -m:1 --configfile "$work/offline.config"
    for configuration in Debug Release; do
      dotnet build "$solution" -p:OfflineProof=true -m:1 -c "$configuration" --no-incremental --no-restore
      # Independent empty-feed package probe. Native test discovery runs in the quality workflow.
      dotnet "$root/tests/bin/$configuration/net10.0/Azesp.Attributes.Tests.dll"
    done
  done
)
cp "$root/src/Azesp.Attributes/"*.cs "$root/src/Azesp.Attributes/"*.csproj "$work/build/"
cd "$work/build"
printf '<configuration><packageSources><clear/><add key="empty" value="%s"/></packageSources></configuration>' "$work/empty" > NuGet.Config
dotnet restore --configfile NuGet.Config
dotnet pack --no-restore -c Release -o "$work/feed"
mkdir "$work/repeat" "$work/second-feed"
cp *.cs *.csproj NuGet.Config "$work/repeat/"
(
  cd "$work/repeat"
  dotnet restore --configfile NuGet.Config
  dotnet pack --no-restore -c Release -o "$work/second-feed"
)
sha256sum "$work/feed/"*.nupkg "$work/second-feed/"*.nupkg
for f in "$work/feed/"*.nupkg "$work/second-feed/"*.nupkg; do unzip -p "$f" "*.dll" | sha256sum; done
cmp "$work/feed/"*.nupkg "$work/second-feed/"*.nupkg
python3 - "$work/feed/Azesp.Attributes.0.1.0-local.nupkg" <<'PY'
import sys,zipfile,xml.etree.ElementTree as ET
with zipfile.ZipFile(sys.argv[1]) as z:
 assert [n for n in z.namelist() if n.endswith('.dll')]==['lib/net10.0/Azesp.Attributes.dll']
 assert not ET.fromstring(z.read('Azesp.Attributes.nuspec')).findall('.//{*}dependency')
PY
cd "$work/consumer"
cp "$root/tests/Program.cs" .
cat > Consumer.csproj <<'XML'
<Project Sdk="Microsoft.NET.Sdk"><PropertyGroup><OutputType>Exe</OutputType><TargetFramework>net10.0</TargetFramework><ImplicitUsings>enable</ImplicitUsings><Nullable>enable</Nullable><TreatWarningsAsErrors>true</TreatWarningsAsErrors></PropertyGroup><ItemGroup><PackageReference Include="Azesp.Attributes" Version="0.1.0-local"/></ItemGroup></Project>
XML
printf '<configuration><packageSources><clear/><add key="local" value="%s"/></packageSources></configuration>' "$work/feed" > NuGet.Config
dotnet restore --configfile NuGet.Config
dotnet run --no-restore -c Release
cat > Rejected.cs <<'CS'
using Azesp.Attributes;
[BindingAlias("bad")] class WrongAliasTarget { }
[Sensitive] class WrongMarkerTarget { }
class Duplicate { [Sensitive, Sensitive] public int Value { get; set; } }
CS
if dotnet build --no-restore -c Release --no-incremental -clp:ErrorsOnly > negative.log; then
  echo "Invalid attribute usage compiled" >&2
  exit 1
fi
cat negative.log
grep -q 'Rejected.cs(2,.*error CS0592:' negative.log
grep -q 'Rejected.cs(3,.*error CS0592:' negative.log
grep -q 'Rejected.cs(4,.*error CS0579:' negative.log
