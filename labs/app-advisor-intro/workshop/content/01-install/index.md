---
title: Installing Spring Application Advisor (optional)
---

{{< note >}}
This section is optional. To skip the installation, scroll to the bottom and continue to the next section.
{{< /note >}}

There are two ways to get *Spring Application Advisor* into your environment:
- **Option 1: CLI install** downloads the native `advisor` CLI and puts it on your path.
- **Option 2: Maven/Gradle plugin** is for environments where you are not allowed to install CLI tooling. **You can also run Spring Application Advisor from your Maven or Gradle build** instead.

Both options get *Spring Application Advisor* from the Spring Enterprise Repository. Some organizations mirror the Spring Enterprise Repository to an internal Maven repository. Contact your IT staff to find out whether your organization does this, where the mirror lives, and what credentials you'll need.

## Option 1: CLI install

In this option, you'll install the **Spring Application Advisor CLI**. We're simulating downloading it from the Spring Enterprise Repository.

### Step 1: Set Your Spring Enterprise Repository Token

Set your repository token as an environment variable. The token below is a sample and **WILL NOT** work against the real Broadcom Spring Enterprise repository:

```execute
export REPOSITORY_TOKEN=eyJ2ZXIiOiIyIiw_EXAMPLE_TOKEN_nzQOKQc6A
```

For instructions on generating a real token from the Broadcom Support Portal, see [KB article 421110](https://knowledge.broadcom.com/external/article/421110).

```section:begin
title: Windows and macOS examples
```
Windows (PowerShell):
```bash
$env:REPOSITORY_TOKEN="your-token-here"
```

Windows (Command Prompt):
```cmd
set REPOSITORY_TOKEN=your-token-here
```

```section:end
```

### Step 2: Download and Install the CLI

Download the Spring Application Advisor CLI for Linux:

```execute
curl -L -H "Authorization: Bearer $REPOSITORY_TOKEN" -o advisor-cli.tar -X GET https://packages.broadcom.com/artifactory/spring-enterprise/com/vmware/tanzu/spring/application-advisor-cli-linux/1.7.2/application-advisor-cli-linux-1.7.2.tar
```

To run `advisor` from anywhere, extract the archive into a directory on your `$PATH`. In this environment, the user's home `bin` folder is already on the path:

```execute
echo $PATH | grep /home/eduk8s/bin
```

Extract the archive there:

```execute
tar -xf advisor-cli.tar --strip-components=1 --exclude=./META-INF -C /home/eduk8s/bin
```

```section:begin
title: Windows and macOS examples
```

Windows (PowerShell):
```bash
echo $env:PATH
curl -L -H "Authorization: Bearer $env:REPOSITORY_TOKEN" -o advisor-cli.tar -X GET https://packages.broadcom.com/artifactory/spring-enterprise/com/vmware/tanzu/spring/application-advisor-cli-windows/1.7.2/application-advisor-cli-windows-1.7.2.tar
tar -xf advisor-cli.tar --strip-components=1 --exclude=./META-INF -C <directory>
```

Windows (Command Prompt):
```bash
echo %PATH%
curl -L -H "Authorization: Bearer %REPOSITORY_TOKEN%" -o advisor-cli.tar -X GET https://packages.broadcom.com/artifactory/spring-enterprise/com/vmware/tanzu/spring/application-advisor-cli-windows/1.7.2/application-advisor-cli-windows-1.7.2.tar
tar -xf advisor-cli.tar --strip-components=1 --exclude=./META-INF -C <directory>
```

MacOS (Intel):
```bash
echo $PATH
curl -L -H "Authorization: Bearer $REPOSITORY_TOKEN" -o advisor-cli.tar -X GET https://packages.broadcom.com/artifactory/spring-enterprise/com/vmware/tanzu/spring/application-advisor-cli-macos/1.7.2/application-advisor-cli-macos-1.7.2.tar
tar -xf advisor-cli.tar --strip-components=1 --exclude=./META-INF -C <directory>
```

MacOS (ARM64/Apple Silicon):
```bash
echo $PATH
curl -L -H "Authorization: Bearer $REPOSITORY_TOKEN" -o advisor-cli.tar -X GET https://packages.broadcom.com/artifactory/spring-enterprise/com/vmware/tanzu/spring/application-advisor-cli-macos-arm64/1.7.2/application-advisor-cli-macos-arm64-1.7.2.tar
tar -xf advisor-cli.tar --strip-components=1 --exclude=./META-INF -C <directory>
```

```section:end
```

### Step 3: Verify Installation

Confirm the CLI is installed and on your path:

```execute
advisor --version
```

You should see the installed version printed to the terminal. The CLI is now ready — in the next section, we'll run Application Advisor against a sample application.

## Option 2: Maven/Gradle plugin

Some organizations don't allow additional CLI tooling on developer machines or build agents. Since version 1.7, *Spring Application Advisor* can therefore also be run **from your build**, through the *Tanzu Spring Build Plugins* for Maven and Gradle. The Maven plugin adds a goal and the Gradle plugin adds a task, and both run the same commands as the CLI.

There is no separate installation. The plugin resolves the *Application Advisor* CLI for your operating system like any other artifact from the repositories your build already uses, and then runs the command you pass to it. All you need is:
- Maven 3.6.3 to 3.9.x, or Gradle 6.9.4 to 9.4.1
- Access to the Spring Enterprise Repository configured for your build, which is the same repository the CLI is downloaded from in option 1

Declare the plugin once in your build file.

Maven (`pom.xml`):
```xml
<build>
  <plugins>
    <plugin>
      <groupId>com.vmware.tanzu.spring</groupId>
      <artifactId>tanzu-spring-maven-plugin</artifactId>
      <version>1.0.0</version>
    </plugin>
  </plugins>
</build>
```

Gradle (`build.gradle`):
```groovy
plugins {
  id 'com.vmware.tanzu.spring' version '1.0.0'
}
```

Then pass the *Application Advisor* command to the plugin goal or task. What you would run as `advisor upgrade-plan get` with the CLI becomes:

Maven:
```bash
./mvnw tanzu-spring:advisor -Dcommand="upgrade-plan get"
```

Gradle:
```bash
./gradlew tanzuAdvisor --command="upgrade-plan get"
```

{{< note >}}
By default, the plugin runs the *Application Advisor* version it was released with, which can be older than the latest release. Set the version explicitly to use a newer one, for example with `-DadvisorVersion=1.7.2` for Maven and `--advisor-version 1.7.2` for Gradle, or permanently in the plugin configuration (`<advisorVersion>` for Maven, `tanzuAdvisor { version = '1.7.2' }` for Gradle).
{{< /note >}}

You will try this in the next section. Apart from that, this workshop uses the CLI. Whenever you see an `advisor` command, remember that it can be run through the build plugins in exactly the same way.