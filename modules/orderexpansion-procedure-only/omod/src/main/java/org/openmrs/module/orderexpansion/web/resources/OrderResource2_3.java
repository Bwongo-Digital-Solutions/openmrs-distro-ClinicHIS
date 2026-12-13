package org.openmrs.module.orderexpansion.web.resources;

import org.openmrs.DrugOrder;
import org.openmrs.Order;
import org.openmrs.OrderType;
import org.openmrs.ReferralOrder;
import org.openmrs.TestOrder;
import org.openmrs.api.OrderContext;
import org.openmrs.api.context.Context;
import org.openmrs.module.orderexpansion.api.model.ProcedureOrder;
import org.openmrs.module.webservices.rest.web.RestConstants;
import org.openmrs.module.webservices.rest.web.annotation.Resource;
import org.openmrs.module.webservices.rest.web.v1_0.resource.openmrs2_2.OrderResource2_2;

@Resource(name = RestConstants.VERSION_1 + "/order", supportedClass = Order.class, order = 10, supportedOpenmrsVersions = {"2.8.* - 9.*"})
public class OrderResource2_3 extends OrderResource2_2 {
  private static final String PROCEDURE_ORDER_TYPE_UUID = "b4a7c280-369e-4d12-9ce8-18e36783fed6";

  @Override public Order save(Order delegate) {
    return Context.getOrderService().saveOrder(delegate, setOrderContext(delegate));
  }

  private OrderContext setOrderContext(Order order) {
    OrderContext context = new OrderContext();
    OrderType type = Context.getOrderService().getOrderTypeByConcept(order.getConcept());
    if (type == null && order instanceof DrugOrder) type = Context.getOrderService().getOrderTypeByUuid(OrderType.DRUG_ORDER_TYPE_UUID);
    else if (type == null && order instanceof TestOrder) type = Context.getOrderService().getOrderTypeByUuid(OrderType.TEST_ORDER_TYPE_UUID);
    else if (type == null && order instanceof ReferralOrder) type = Context.getOrderService().getOrderTypeByUuid(OrderType.REFERRAL_ORDER_TYPE_UUID);
    else if (type == null && order instanceof ProcedureOrder) type = Context.getOrderService().getOrderTypeByUuid(PROCEDURE_ORDER_TYPE_UUID);
    context.setCareSetting(null);
    context.setOrderType(type);
    return context;
  }
}
