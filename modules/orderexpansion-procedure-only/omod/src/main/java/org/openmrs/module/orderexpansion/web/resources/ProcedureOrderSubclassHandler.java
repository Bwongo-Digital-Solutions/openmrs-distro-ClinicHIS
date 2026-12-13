package org.openmrs.module.orderexpansion.web.resources;

import io.swagger.models.Model;
import io.swagger.models.ModelImpl;
import io.swagger.models.properties.IntegerProperty;
import io.swagger.models.properties.RefProperty;
import io.swagger.models.properties.StringProperty;
import org.openmrs.Order;
import org.openmrs.ServiceOrder;
import org.openmrs.api.context.Context;
import org.openmrs.module.orderexpansion.api.model.ProcedureOrder;
import org.openmrs.module.webservices.docs.swagger.core.property.EnumProperty;
import org.openmrs.module.webservices.rest.web.RequestContext;
import org.openmrs.module.webservices.rest.web.annotation.PropertyGetter;
import org.openmrs.module.webservices.rest.web.annotation.SubClassHandler;
import org.openmrs.module.webservices.rest.web.api.RestService;
import org.openmrs.module.webservices.rest.web.representation.CustomRepresentation;
import org.openmrs.module.webservices.rest.web.representation.DefaultRepresentation;
import org.openmrs.module.webservices.rest.web.representation.FullRepresentation;
import org.openmrs.module.webservices.rest.web.representation.Representation;
import org.openmrs.module.webservices.rest.web.resource.api.PageableResult;
import org.openmrs.module.webservices.rest.web.resource.impl.BaseDelegatingSubclassHandler;
import org.openmrs.module.webservices.rest.web.resource.impl.DelegatingResourceDescription;
import org.openmrs.module.webservices.rest.web.resource.impl.DelegatingSubclassHandler;
import org.openmrs.module.webservices.rest.web.response.ResourceDoesNotSupportOperationException;

@SubClassHandler(supportedClass = ProcedureOrder.class, supportedOpenmrsVersions = {"2.8.* - 9.*"})
public class ProcedureOrderSubclassHandler extends BaseDelegatingSubclassHandler<Order, ProcedureOrder> implements DelegatingSubclassHandler<Order, ProcedureOrder> {
  private OrderResource2_3 orderResource() {
    return (OrderResource2_3) Context.getService(RestService.class).getResourceBySupportedClass(Order.class);
  }
  @Override public String getTypeName() { return "procedureorder"; }
  @Override public PageableResult getAllByType(RequestContext c) throws ResourceDoesNotSupportOperationException { throw new ResourceDoesNotSupportOperationException(); }
  @Override public ProcedureOrder newDelegate() { return new ProcedureOrder(); }
  @Override public DelegatingResourceDescription getUpdatableProperties() throws ResourceDoesNotSupportOperationException { return orderResource().getUpdatableProperties(); }
  @PropertyGetter("display") public static String getDisplay(ProcedureOrder d) {
    OrderResource2_3 r = (OrderResource2_3) Context.getService(RestService.class).getResourceBySupportedClass(Order.class);
    return r.getDisplayString(d);
  }
  @Override public DelegatingResourceDescription getRepresentationDescription(Representation rep) {
    DelegatingResourceDescription d = orderResource().getRepresentationDescription(rep);
    if (d == null) return null;
    boolean full = rep instanceof FullRepresentation;
    boolean custom = rep instanceof CustomRepresentation;
    if (rep instanceof DefaultRepresentation || full || custom) {
      d.addProperty("specimenSource", full ? Representation.FULL : Representation.REF);
      d.addProperty("laterality");
      d.addProperty("clinicalHistory");
      d.addProperty("frequency", full ? Representation.DEFAULT : Representation.REF);
      d.addProperty("numberOfRepeats");
      d.addProperty("specimenType", full ? Representation.FULL : Representation.REF);
      d.addProperty("bodySite", full ? Representation.FULL : Representation.REF);
      d.addProperty("relatedProcedure", full ? Representation.FULL : Representation.REF);
    }
    return d;
  }
  @Override public DelegatingResourceDescription getCreatableProperties() {
    DelegatingResourceDescription d = orderResource().getCreatableProperties();
    d.addProperty("specimenSource"); d.addProperty("laterality"); d.addProperty("clinicalHistory");
    d.addProperty("frequency"); d.addProperty("numberOfRepeats"); d.addProperty("orderType");
    d.addProperty("bodySite"); d.addProperty("specimenType"); d.addProperty("commentToFulfiller");
    d.addProperty("scheduledDate"); d.addProperty("relatedProcedure");
    return d;
  }
  @Override public Model getGETModel(Representation rep) {
    ModelImpl m = (ModelImpl) orderResource().getGETModel(rep);
    m.property("laterality", new EnumProperty(ServiceOrder.Laterality.class))
      .property("clinicalHistory", new StringProperty()).property("numberOfRepeats", new IntegerProperty());
    if (rep instanceof DefaultRepresentation) {
      m.property("specimenSource", new RefProperty("#/definitions/ConceptGetRef"))
       .property("frequency", new RefProperty("#/definitions/OrderfrequencyGetRef"));
    } else if (rep instanceof FullRepresentation) {
      m.property("specimenSource", new RefProperty("#/definitions/ConceptGet"))
       .property("frequency", new RefProperty("#/definitions/OrderfrequencyGet"));
    }
    return m;
  }
  @Override public Model getCREATEModel(Representation rep) {
    ModelImpl m = (ModelImpl) orderResource().getCREATEModel(rep);
    return m.property("specimenSource", new StringProperty().example("uuid"))
      .property("laterality", new EnumProperty(ProcedureOrder.Laterality.class))
      .property("clinicalHistory", new StringProperty()).property("frequency", new StringProperty().example("uuid"))
      .property("numberOfRepeats", new IntegerProperty());
  }
}
