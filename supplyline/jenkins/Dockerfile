FROM jenkins/jenkins:2.479.1-lts-jdk17

USER root

# Create flag file
RUN echo "d41d8cd98f00b204e9800998ecf8427e" > /root/proof.txt \
    && chmod 0700 /root/proof.txt \
    && chown root:root /root/proof.txt

# Skip the setup wizard
ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false"

# Copy groovy init script to create the deployer user
COPY security.groovy /usr/share/jenkins/ref/init.groovy.d/security.groovy

# Run Jenkins as root (common in Docker deployments)
# This means Groovy Script Console commands execute as root
ENV JENKINS_HOME=/var/jenkins_home
RUN mkdir -p /var/jenkins_home && chown root:root /var/jenkins_home
