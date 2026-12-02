FROM wazuh/wazuh-manager:4.9.0

COPY config/wazuh_cluster/wazuh_manager.conf /var/ossec/etc/ossec.conf
COPY rules/ave_identidad_rules.xml /var/ossec/etc/rules/ave_identidad_rules.xml
COPY rules/local_rules.xml /var/ossec/etc/rules/local_rules.xml

RUN chown -R wazuh:wazuh /var/ossec/etc/rules/ \
    && chown wazuh:wazuh /var/ossec/etc/ossec.conf

EXPOSE 1514/tcp 1515/tcp 514/udp 55000/tcp
