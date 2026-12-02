FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y curl apt-transport-https lsb-release gnupg2 procps && \
    curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | gpg --no-default-keyring --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg --import && \
    chmod 644 /usr/share/keyrings/wazuh.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" | tee /etc/apt/sources.list.d/wazuh.list && \
    apt-get update && \
    WAZUH_MANAGER="wazuh.manager" apt-get install -y wazuh-agent=4.9.0-1 && \
    rm -rf /var/lib/apt/lists/*

RUN sed -i 's/MANAGER_IP/wazuh.manager/g' /var/ossec/etc/ossec.conf && \
    sed -i '/<\/ossec_config>/i \
  <localfile>\n    <log_format>json</log_format>\n    <location>/var/log/suricata-ids/eve.json</location>\n  </localfile>' /var/ossec/etc/ossec.conf

CMD ["/bin/bash", "-c", "/var/ossec/bin/wazuh-control start && tail -f /var/ossec/logs/ossec.log"]
