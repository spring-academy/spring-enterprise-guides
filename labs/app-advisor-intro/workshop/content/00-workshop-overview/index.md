---
title: Introducing Spring Application Advisor
---

**Spring Application Advisor** [(Docs)](https://techdocs.broadcom.com/tnz-spring-app-advisor) is a *VMware Tanzu Spring* capability for continuously and incrementally upgrading Spring dependencies in all your Git repositories.

Spring Application Advisor detects if there is a new version available for upgrading your Spring dependencies, and automatically applies necessary changes in your build configuration and Java files with the help of **OpenRewrite**.

![Sample Upgrade Plan](advisor-upgrade-plan.png)

To make those changes available for review, *Spring Application Advisor* is able to create pull requests to make it as easy as possible to integrate it into the existing CI/CD processes.

![Sample Pull Request](advisor-pull-request.png)

#### OpenRewrite

[OpenRewrite](https://openrewrite.org/) is an automated refactoring ecosystem for source code, enabling developers to effectively eliminate technical debt within their repositories at scale.

It consists of an auto-refactoring engine that runs prepackaged, refactoring recipes for common framework migrations, security fixes, and stylistic consistency tasks -- reducing your coding effort from hours or days to minutes. Build tool plugins like the OpenRewrite Gradle plugin and the OpenRewrite Maven plugin help you run these recipes on one repository at a time.

In addition to the recipes available as open-source, *Spring Application Advisor* also has access to our commercial recipes built with the expertise of the Spring team.

#### How *Spring Application Advisor* works
*Spring Application Advisor* is available as a **native CLI**. Since version 1.7, the same commands can also be run **from a Maven or Gradle build** through the *Tanzu Spring Build Plugins*, for environments where no CLI tooling can be installed.

The native CLI is responsible for:
- Updating the dependencies of a Git repository to their latest available patch versions, including the commercial patches and hotfixes of the *Spring Enterprise* subscription
- Generating the dependency tree and the build tool versions of a Git repository
- Computing the upgrade plan, which is the list of Spring dependencies or tools that must be upgraded together (using *OpenRewrite* recipes) to the next release
- Running the refactors that apply the corresponding dependency version changes and Java API upgrades, if needed, using the *OpenRewrite* recipes
- (Optional) Creating pull requests with the refactors

It is recommended that the **CLI is integrated into the CI/CD pipeline**, so that the Git repositories are continuously analyzed for available upgrades. It makes developers aware that a new version is available and, through the generated pull request, shows exactly what the upgrade would change and how big its scope is, so that developers can decide whether and when such a change is reviewed and merged.

#### What you will learn in this workshop

In this workshop, you will:
- Install the Spring Application Advisor CLI, and learn how to run it from a Maven or Gradle build instead
- **Patch** a Spring Boot 2.7 application to the latest available patch versions of all its dependencies
- **Upgrade** that application all the way **to Spring Boot 4** step by step
- Use **advanced flags** like `--squash` and `--force` to accelerate upgrades
- Run **commercial OpenRewrite recipes directly** using the Maven plugin
- Set up **custom upgrade mappings** for shared internal libraries
- Learn how to integrate *Spring Application Advisor* into your **CI/CD pipelines**
