FROM node:24-trixie

ARG DSH_VERSION=0.2.2-rc.5
RUN npm install --global "@deepseek-ai/dsh@${DSH_VERSION}" \
    && install -d -o node -g node /home/node/.dsh /workspace

ARG PNPM_VERSION=10.32.1
RUN npm install --global "pnpm@${PNPM_VERSION}"

ARG BUN_VERSION=1.4.5
RUN npm install --global "bun@${BUN_VERSION}" && bun --version

ENV DSH_HOME=/home/node/.dsh
WORKDIR /workspace
USER node
EXPOSE 3080

# Listen on the container IP so Docker port publishing can reach DSH.
# DSH_LAN_IP is the browser-facing address, not the container listener.
CMD ["sh", "-ec", "ip=$(hostname -i | awk '{print $1}'); access_ip=${DSH_LAN_IP:-127.0.0.1}; exec dsh web --host \"$ip\" --port 3080 --no-open --public-url \"http://$access_ip:3080/\" --trusted-host \"$access_ip:3080\""]
