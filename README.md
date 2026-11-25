# README

This repository contains the [Spring Enterprise](spring.academy/guides) guides content.

## Running a lab locally

`run-lab-locally.sh` deploys a single lab with Educates in Docker, using the same
manifest (`resources/apply/<workshop-id>.yaml`) as the real deployment.

### Prerequisites

- Docker
- The [Educates CLI](https://docs.educates.dev/) (`educates`)
- Python 3 with PyYAML

### Provide the Application Advisor CLI and the Tanzu Spring Maven plugin

The lab uses two commercial artifacts from the Spring Enterprise repository:

- `application-advisor-cli-linux-<version>.tar`, the Application Advisor CLI
- `tanzu-spring-maven-plugin-<version>.tar`, a Maven repository with the Tanzu
  Spring Maven plugin, which runs Application Advisor from the Maven build

In the real deployment an initContainer downloads both from a Google Cloud
Storage bucket. That is not possible locally, so **both tars have to be in the
root of this repository before running the script**. `fetch-app-advisor-artifacts.sh`
downloads them from the Spring Enterprise repository:

```bash
./fetch-app-advisor-artifacts.sh
```

It needs Maven and access to the Spring Enterprise repository configured in
`~/.m2/settings.xml`, see the
[documentation](https://techdocs.broadcom.com/us/en/truesource-software/platform/truesource-spring-enterprise/commercial/tse/guide-artifact-repository-developers.html).
The tars are ignored by Git. If there are several versions of a tar in the root
of the repository, `run-lab-locally.sh` uses the most recent one.

### Run

```bash
./run-lab-locally.sh              # lists the available labs
./run-lab-locally.sh app-advisor-intro
```

The script generates a local workshop definition in `labs/<lab>/local-resources`
(pointing at a local web server instead of the in-cluster files server, and
without the Kubernetes-only initContainers, volumes and patches), bundles the
lab content plus the CLI binary and the Maven plugin into `assets.tar`, serves
it on `http://localhost:8082` (override with `PORT`), and deploys the workshop
with `educates docker workshop deploy`. The CLI binary is installed into `~/bin`
and the Maven plugin into `~/.m2/repository` in the session by a generated
`setup.d` script, which replaces the initContainer.

The web server keeps running so the session can refetch its files -- press
Ctrl+C to stop it once you are done. Note that the session setup installs two
JDKs via SDKMAN and builds the sample corporate starters, so it takes a few
minutes before the terminal is usable.

## Updating the Application Advisor version of the app-advisor-intro lab

Lab sessions have no internet access and no credentials for the Spring
Enterprise repository. The deployed workshop therefore downloads the CLI and the
Tanzu Spring Maven plugin from the `academy-artifacts` Google Cloud Storage
bucket, and the workshop setup script makes the plugin available in the local
Maven repository of the session (`~/.m2/repository`).

1. Set `ADVISOR_VERSION` and `PLUGIN_VERSION` in `fetch-app-advisor-artifacts.sh`
   and run it.
2. Upload both tars to the bucket. The script prints the commands, the targets
   are:
   - `gs://academy-artifacts/spring/binaries/application-advisor-cli-linux/application-advisor-cli-linux-<version>.tar`
   - `gs://academy-artifacts/spring/binaries/tanzu-spring-maven-plugin/tanzu-spring-maven-plugin-<version>.tar`
3. Set the same versions in `SOURCE_FILE_NAME` and `PLUGIN_SOURCE_FILE_NAME` in
   `resources/apply/spring-enterprise-guides-app-advisor-intro.yaml`.
4. Update the versions in the workshop content
   (`labs/app-advisor-intro/workshop/content`), in particular the download URLs
   in the *Installing Spring Application Advisor* section, and the plugin
   command in the *Your First Step(s)* section.

The plugin runs the CLI that is already installed in the session. The workshop
setup script registers a small launcher for it in the local Maven repository,
under the coordinates the plugin resolves the CLI from, so the binary is not
copied a second time.