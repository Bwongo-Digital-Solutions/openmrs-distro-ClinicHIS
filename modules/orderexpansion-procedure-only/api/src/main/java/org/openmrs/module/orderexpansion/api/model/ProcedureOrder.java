package org.openmrs.module.orderexpansion.api.model;

import javax.validation.constraints.Min;
import javax.validation.constraints.Size;
import org.openmrs.Concept;
import org.openmrs.OrderFrequency;
import org.openmrs.ServiceOrder;

/** Procedure order model adapted from EPCare Order Expansion 5.1.1. */
public class ProcedureOrder extends ServiceOrder {
  private static final long serialVersionUID = 1L;
  private Concept specimenType;
  private Concept bodySite;
  private Concept specimenSource;
  private OrderFrequency frequency;
  private Concept location;
  private ServiceOrder.Laterality laterality;
  @Size(max = 2000, message = "Clinical history exceeds maximum length of 2000 characters")
  private String clinicalHistory;
  @Min(value = 1, message = "Number of repeats must be at least 1")
  private Integer numberOfRepeats;
  private ProcedureOrder relatedProcedure;

  @Override public ProcedureOrder copy() { ProcedureOrder n = new ProcedureOrder(); super.copyHelper(n); return n; }
  @Override public ProcedureOrder cloneForDiscontinuing() { ProcedureOrder n = new ProcedureOrder(); super.cloneForDiscontinuingHelper(n); return n; }
  @Override public ProcedureOrder cloneForRevision() { ProcedureOrder n = new ProcedureOrder(); super.cloneForRevisionHelper(n); return n; }
  public Concept getSpecimenType() { return specimenType; }
  public void setSpecimenType(Concept v) { specimenType = v; }
  public Concept getBodySite() { return bodySite; }
  public void setBodySite(Concept v) { bodySite = v; }
  public Concept getSpecimenSource() { return specimenSource; }
  public void setSpecimenSource(Concept v) { specimenSource = v; }
  public OrderFrequency getFrequency() { return frequency; }
  public void setFrequency(OrderFrequency v) { frequency = v; }
  public Concept getLocation() { return location; }
  public void setLocation(Concept v) { location = v; }
  public ServiceOrder.Laterality getLaterality() { return laterality; }
  public void setLaterality(ServiceOrder.Laterality v) { laterality = v; }
  public String getClinicalHistory() { return clinicalHistory; }
  public void setClinicalHistory(String v) { clinicalHistory = v; }
  public Integer getNumberOfRepeats() { return numberOfRepeats; }
  public void setNumberOfRepeats(Integer v) { numberOfRepeats = v; }
  public ProcedureOrder getRelatedProcedure() { return relatedProcedure; }
  public void setRelatedProcedure(ProcedureOrder v) { relatedProcedure = v; }
}
