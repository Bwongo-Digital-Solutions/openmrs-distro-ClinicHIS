package org.openmrs.module.orderexpansion.advice;

import java.lang.reflect.Method;
import org.apache.commons.logging.Log;
import org.apache.commons.logging.LogFactory;
import org.openmrs.Order;
import org.openmrs.OrderType;
import org.openmrs.api.OrderContext;
import org.openmrs.api.OrderService;
import org.openmrs.api.context.Context;
import org.openmrs.module.orderexpansion.api.model.ProcedureOrder;
import org.springframework.aop.MethodBeforeAdvice;

/** Ensures ProcedureOrder is persisted with the ClinicHIS Procedure Order type. */
public class EnhanceOrderContextForCustomTypesAdvice implements MethodBeforeAdvice {
  private static final Log log = LogFactory.getLog(EnhanceOrderContextForCustomTypesAdvice.class);
  private static final String PROCEDURE_ORDER_TYPE_UUID = "b4a7c280-369e-4d12-9ce8-18e36783fed6";
  @Override public void before(Method method, Object[] args, Object target) throws Throwable {
    if (!"saveOrder".equals(method.getName()) || args.length == 0 || !(args[0] instanceof ProcedureOrder)) return;
    try {
      Order order = (Order) args[0];
      OrderContext context = args.length > 1 && args[1] instanceof OrderContext ? (OrderContext) args[1] : null;
      OrderService service = Context.getOrderService();
      OrderType correct = service.getOrderTypeByUuid(PROCEDURE_ORDER_TYPE_UUID);
      if (correct == null) throw new IllegalStateException("ClinicHIS Procedure Order type is missing: " + PROCEDURE_ORDER_TYPE_UUID);
      OrderType current = order.getOrderType();
      if (current == null || !PROCEDURE_ORDER_TYPE_UUID.equals(current.getUuid())) {
        order.setOrderType(correct);
        if (context != null) context.setOrderType(correct);
      }
    } catch (Exception e) {
      log.error("Unable to set Procedure Order type", e);
      throw e;
    }
  }
}
