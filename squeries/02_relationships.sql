-- Связи между таблицами

ALTER TABLE osago.Clients
    ADD FOREIGN KEY (client_type_id) REFERENCES osago.ClientTypes (client_type_id);

ALTER TABLE osago.Vehicles
    ADD FOREIGN KEY (category_id) REFERENCES osago.VehicleCategories (category_id);

ALTER TABLE osago.VehicleOwnerships
    ADD FOREIGN KEY (vehicle_id) REFERENCES osago.Vehicles (vehicle_id),
        FOREIGN KEY (client_id) REFERENCES osago.Clients (client_id);

ALTER TABLE osago.BaseTariffs
    ADD FOREIGN KEY (category_id) REFERENCES osago.VehicleCategories (category_id),
        FOREIGN KEY (client_type_id) REFERENCES osago.ClientTypes (client_type_id),
        FOREIGN KEY (legal_act_id) REFERENCES osago.LegalActs (legal_act_id);

ALTER TABLE osago.Policies
    ADD FOREIGN KEY (policyholder_id) REFERENCES osago.Clients (client_id),
        FOREIGN KEY (ownership_id) REFERENCES osago.VehicleOwnerships (ownership_id),
        FOREIGN KEY (tariff_id) REFERENCES osago.BaseTariffs (tariff_id),
        FOREIGN KEY (policy_status_id) REFERENCES osago.PolicyStatuses (policy_status_id);

ALTER TABLE osago.InsuranceClaims
    ADD FOREIGN KEY (policy_id) REFERENCES osago.Policies (policy_id),
        FOREIGN KEY (claim_status_id) REFERENCES osago.ClaimStatuses (claim_status_id);

ALTER TABLE osago.InsurancePayments
    ADD FOREIGN KEY (claim_id) REFERENCES osago.InsuranceClaims (claim_id);