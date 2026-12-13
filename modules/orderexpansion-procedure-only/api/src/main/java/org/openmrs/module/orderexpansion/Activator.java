package org.openmrs.module.orderexpansion;

import org.apache.commons.logging.Log;
import org.apache.commons.logging.LogFactory;
import org.openmrs.module.BaseModuleActivator;

public class Activator extends BaseModuleActivator {
  private static final Log log = LogFactory.getLog(Activator.class);
  @Override public void startup() { log.info("Starting ClinicHIS Procedure Order Expansion module"); }
  @Override public void shutdown() { log.info("Stopping ClinicHIS Procedure Order Expansion module"); }
}
