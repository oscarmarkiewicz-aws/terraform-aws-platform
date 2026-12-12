# Node.js LTS from the ECR Public mirror of the official image (no Docker Hub rate limits in CodeBuild).
# The target platform (linux/amd64) is set with docker build --platform in buildspec.yml.
FROM public.ecr.aws/docker/library/node:26-alpine

WORKDIR /app

# RDS CA bundle for all commercial regions, used to verify the database certificate
RUN mkdir -p /app/certs \
 && wget -q -O /app/certs/global-bundle.pem https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem \
 && chmod 644 /app/certs/global-bundle.pem

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY server.js ./

ENV NODE_ENV=production PORT=3000
EXPOSE 3000

USER node
CMD ["node", "server.js"]
