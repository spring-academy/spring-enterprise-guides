---
title: Workshop Summary
---

In this workshop, we explored the capabilities of **Spring Application Advisor** by upgrading a Spring Boot 2.7 / Java 8 application all the way to **Spring Boot 4**.

Here is what we covered:
- **Installation of the Spring Application Advisor CLI**, and running *Application Advisor* from a Maven or Gradle build with the *Tanzu Spring Build Plugins* as an alternative
- **Patching**: Using `advisor patch apply` to move all dependencies to the latest available patch versions, and excluding individual dependencies with the `ignore` block in `.advisor.yml`. With the Spring Enterprise Repository configured, this also includes commercial patches for versions that are out of open-source support
- **Incremental upgrades**: Using `advisor build-config get`, `advisor upgrade-plan get`, and `advisor upgrade-plan apply` to upgrade step by step
- **Java and build tools**: Using `--build-tools-latest` to also upgrade Java and the build tool wrappers as far as your dependencies allow
- **Code style preservation**: Using `--after-upgrade-cmd` to automatically run formatters after upgrades
- **Debugging upgrades**: Using `--debug` to see which OpenRewrite recipes are being applied
- **Squashing steps**: Using `--squash=<N>` to combine multiple upgrade steps into one, and `--squash-all` to combine all of them
- **Forcing upgrades**: Using `--force` to proceed when unmapped libraries block the upgrade plan
- **Dependency conflicts**: Understanding `--accept-no-alignment` for handling version misalignments
- **OpenRewrite recipes**: Running commercial Spring recipes directly using the OpenRewrite Maven plugin
- **Custom mappings**: Configuring upgrade mappings for shared internal libraries, keeping them current with `advisor mapping update`, and controlling the plan with blocked versions and ignored restrictions in `.advisor.yml`
- **CI/CD integration**: Setting up continuous upgrades and continuous patches with `--push` and `--from-yml`, and using exit codes and JSON reports for automation

Now it's time to start upgrading your applications!
More information is available in the [official documentation](https://techdocs.broadcom.com/tnz-spring-app-advisor).
