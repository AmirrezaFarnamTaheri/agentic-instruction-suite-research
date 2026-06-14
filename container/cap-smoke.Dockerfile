FROM node:20-alpine

WORKDIR /suite
COPY package.json ./package.json
COPY tools/portable-suite.mjs ./tools/portable-suite.mjs
COPY unified-suite ./unified-suite

RUN node --version \
  && node tools/portable-suite.mjs eval

CMD ["node", "tools/portable-suite.mjs", "audit"]
