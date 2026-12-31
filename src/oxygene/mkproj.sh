#!/bin/bash
# usage: mkproj.sh name guidSuffix file...   (files relative to src/oxygene)
name=$1; g=$2; shift 2
{
cat <<X
<Project DefaultTargets="Build" xmlns="http://schemas.microsoft.com/developer/msbuild/2003" ToolsVersion="4.0">
  <PropertyGroup>
    <ProductVersion>3.5</ProductVersion>
    <RootNamespace>$name</RootNamespace>
    <ProjectGuid>{7D1C3B52-4C0E-4B7A-9A53-0F5E2A61D9$g}</ProjectGuid>
    <OutputType>Executable</OutputType>
    <AssemblyName>$name</AssemblyName>
    <Configuration Condition="'\$(Configuration)' == ''">Release</Configuration>
    <Mode>Island</Mode>
    <SubMode>Linux</SubMode>
    <DelphiCompatibility>True</DelphiCompatibility>
    <WarnOnCaseMismatch>False</WarnOnCaseMismatch>
    <OutputPath>..\..\out</OutputPath>
  </PropertyGroup>
  <ItemGroup>
    <Reference Include="gc" />
    <Reference Include="Island" />
    <Reference Include="rtl" />
    <Reference Include="Elements" />
  </ItemGroup>
  <ItemGroup>
    <Compile Include="SysUtils.pas" />
    <Compile Include="Classes.pas" />
    <Compile Include="Holon.TestData.pas" />
X
for f in "$@"; do echo "    <Compile Include=\"$f\" />"; done
cat <<X
  </ItemGroup>
  <Import Project="\$(MSBuildExtensionsPath)\RemObjects Software\Elements\RemObjects.Elements.targets" />
</Project>
X
} > $name.elements
