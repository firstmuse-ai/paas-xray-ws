FROM alpine:3.20
COPY xray.dat /usr/local/xray/xray.dat
RUN gzip -dc /usr/local/xray/xray.dat > /usr/local/xray/xray && chmod +x /usr/local/xray/xray && rm /usr/local/xray/xray.dat
COPY config.template.json /usr/local/xray/config.template.json
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENV PORT=8080
EXPOSE 8080
CMD ["/entrypoint.sh"]
