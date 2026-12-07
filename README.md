<!-- SPDX-License-Identifier: MIT-0 -->

# Tifo JavaScript service template

A small Fastify HTTP service in plain JavaScript with native ES modules and the shared Tifo runtime, CI, and container contract. The starter runs directly on Node.js with no build step and no external services. The template is private, so your GitHub credentials need access to it and permission to create the destination repository.

## Start a service

```sh
tifo init --owner YOUR_ORG --name orders-api --template javascript --dir ./orders-api
cd orders-api
make setup
make run
```

Use the Node.js version in `.node-version` and the npm version in `package.json`. The Node.js 26.14.0 distribution includes npm 11.21.3. The Make targets use GNU Make and standard Unix tools on Linux, macOS, or WSL2. On other platforms run the same npm scripts, starting with `npm ci` and `npm start`. Docker and network access are required for image builds and security scans. For an existing npm application, run Tifo from its clone with `--on-existing adopt`.

The lockfile pins the full dependency tree. `npm ci` rejects drift and the project disables install-time scripts. If you add a dependency that needs a lifecycle script, review it and document the policy change before allowing it.

## Runtime contract

`GET /healthz` returns `200` and `ok\n`. `GET /readyz` returns the same response while accepting traffic, and `503` with `not ready\n` when the probe is still reachable during a transition. Both responses are plain text and disable caching. On SIGTERM the application withdraws readiness, closes idle connections, and drains active requests within `SHUTDOWN_TIMEOUT`.

See [the environment example](.env.example) for configuration. `PORT` defaults to 8080 and the service binds to all interfaces. Duration values are positive integers with an `ms`, `s`, or `m` suffix. Header and read timers bound incoming traffic. `HTTP_WRITE_TIMEOUT` sets the Fastify handler deadline and socket inactivity timeout. Handlers that call other services should propagate the request's abort signal. The service validates configuration before listening and names invalid settings without exposing their values.

The default JSON logs go to stdout with service name, version, request ID, route pattern, status, and duration. The logger omits raw URLs, authorization headers, and request bodies. Extend the app in `src/service.js` and define JSON schemas for data that enters through new routes. Keep deployment and organization policy in Tifo or in your deployment environment.

## Checks and releases

`make help` lists the developer commands. `make check` runs formatting, ESLint, syntax checks (`make build`), tests, and coverage directly against `src/`. `make test-concurrency` covers concurrent requests and shutdown. Node.js has no direct equivalent of the Go race detector.

Use `make docker-build docker-test` to test the non-root container with a read-only root filesystem. The distroless runtime contains Node, `src/`, and production dependencies. Development tooling stays out of the runtime image. Run `make security` to audit the lockfile, workflows, source, and image. Dependabot opens reviewed updates for npm, Actions, and base image pins. Update the Node pin, npm pin, and Docker digests together.

In a generated repository, a `vMAJOR.MINOR.PATCH` tag on a commit reachable from the default branch triggers a release. It scans the OCI image before publishing the same artifact to GHCR. The release includes version and commit tags, SBOM, provenance, and the image digest. Publishing uses that repository's Actions token. The starter repository itself does not publish images.
