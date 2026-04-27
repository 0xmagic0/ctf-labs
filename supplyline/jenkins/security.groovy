import jenkins.model.*
import hudson.security.*

def instance = Jenkins.getInstance()

// Create the deployer account (matches creds planted on craftcms)
def hudsonRealm = new HudsonPrivateSecurityRealm(false)
hudsonRealm.createAccount("deployer", "BuildAndShip2025!")
instance.setSecurityRealm(hudsonRealm)

// Full control once logged in -Script Console accessible to deployer
def strategy = new FullControlOnceLoggedInAuthorizationStrategy()
strategy.setAllowAnonymousRead(false)
instance.setAuthorizationStrategy(strategy)

instance.save()
