---
title: Your First Step(s) With Spring Application Advisor
---

#### Sample Application

To discover the capabilities of *Spring Application Advisor*, we will use a well known application: [Spring Petclinic](https://github.com/spring-projects/spring-petclinic).
*Spring PetClinic* is a sample application designed to show how the Spring stack can be used to build simple, but powerful database-oriented applications. It demonstrates the use of Spring Boot with Spring MVC and Spring Data JPA.

*Spring PetClinic* is constantly upgraded to the latest versions, so we go back in time and check-out a version from around two years ago when it was still **based on Spring Boot 2.7 and Java 8**.

```execute
git clone {{< param  git_protocol >}}://{{< param  git_host >}}/spring-petclinic && cd spring-petclinic
```

```editor:open-file
file: ~/spring-petclinic/pom.xml
description: Open Maven POM to see used Spring Boot and Java version
line: 1
```
```editor:select-matching-text
file: ~/spring-petclinic/pom.xml
text: "<version>2.7.18</version>"
```
```editor:select-matching-text
file: ~/spring-petclinic/pom.xml
text: "<java.version>1.8</java.version>"
```

The Spring Boot migration from Spring Boot version 2.7 to 3.x (and Spring Framework 6) is challenging due to baseline changes to **Java 17+**, and **Jakarta EE 9+**.

Let's run *Spring PetClinic* to validate that it works before our upgrade.
```terminal:execute
command: cd spring-petclinic && ./mvnw spring-boot:run
session: 2
```

When the application has started, click here to open a new browser tab with the running application.
```dashboard:open-url
url: {{< param  ingress_protocol >}}://petclinic-{{< param  session_name >}}.{{< param  ingress_domain >}}
```

Kill the application.
```terminal:interrupt
session: 2
```

#### Exploring the advisor CLI

*Spring Application Advisor*'s native CLI is called **advisor** and is available for all common operating systems.

Let's start by exploring the available commands.
```execute
advisor --help
```

As you can see, it supports the `build-config`, `upgrade-plan`, `patch`, `mapping`, `advice`, and `recipe` commands. In this workshop, we will focus primarily on the patch and upgrade workflows.

#### Optional: Running Application Advisor from the Maven build

As mentioned in the previous section, *Spring Application Advisor* doesn't have to be installed as a CLI. The *Tanzu Spring Build Plugins* run the same commands from a Maven or Gradle build. Let's try this with our sample application.

Let's declare the *Tanzu Spring Maven Plugin* in the `pom.xml` of our sample application, as shown in the previous section. We also set `advisorVersion` in the plugin configuration so the plugin runs the same *Application Advisor* version as our CLI.
```editor:select-matching-text
file: ~/spring-petclinic/pom.xml
text: "<plugins>"
description: Add the Tanzu Spring Maven Plugin to the POM
before: 0
after: 0
cascade: true
```
```editor:replace-text-selection
file: ~/spring-petclinic/pom.xml
hidden: true
text: |2
    <plugins>
      <plugin>
        <groupId>com.vmware.tanzu.spring</groupId>
        <artifactId>tanzu-spring-maven-plugin</artifactId>
        <version>1.0.0</version>
        <configuration>
          <advisorVersion>1.7.2</advisorVersion>
        </configuration>
      </plugin>
```

{{< note >}}
In your own environment, Maven downloads the plugin and the CLI for your operating system from the Spring Enterprise Repository. 
{{< /note >}}

Now we can use the short form of the plugin goal. Everything in `-Dcommand` is handed over to *Application Advisor*, so every `advisor` command translates to the Maven goal and the Gradle task in the same way. Let's try it with the help of the `patch apply` command.

CLI:
```bash
advisor patch apply --help
```

Maven:
```execute
./mvnw tanzu-spring:advisor -Dcommand="patch apply --help"
```

Gradle:
```bash
./gradlew tanzuAdvisor --command="patch apply --help"
```

You get the same help as with the CLI, this time as part of the Maven build log. We will look at the `patch apply` command in detail on the next page.

Let's revert the change to the `pom.xml`, so that only the changes made by *Application Advisor* show up in the next steps.
```execute
git checkout pom.xml
```

**For the rest of this workshop, we will use the CLI.**
