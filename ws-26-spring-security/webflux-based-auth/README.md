# WebFlux-based auth demo

## Local HTTPS

This module uses a local certificate authority (CA) and a CA-signed localhost certificate. The CA private key and server keystore are ignored by Git and must be generated on each machine.

From the repository root, run:

~~~sh
sh ws-26-spring-security/webflux-based-auth/generate-local-dev-cert.sh
~~~

The app runs at https://localhost:8443. In Postman, open Settings → Certificates, enable CA Certificates, and add:

~~~text
ws-26-spring-security/webflux-based-auth/src/main/resources/local-dev-cert.pem
~~~

Then send GET https://localhost:8443/hello or GET https://localhost:8443/roll. The CA certificate lets Postman validate the local server certificate without disabling SSL verification.

The sample keystore password is changeit. These keys are for local development only; do not use them in production.

If you need to regenerate the certificate, move the ignored .local-ssl directory and local-dev-keystore.p12 aside first, then run the command again.
