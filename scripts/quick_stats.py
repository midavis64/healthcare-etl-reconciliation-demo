"""Optional helper: print quick stats from the raw CSVs (no DB needed)."""

import pandas as pd
from pathlib import Path

RAW = Path(__file__).resolve().parents[1] / "data" / "raw"

def main():
    claims = pd.read_csv(RAW / "claims.csv", parse_dates=["service_date"])
    providers = pd.read_csv(RAW / "providers.csv")
    paid = claims[claims["claim_status"] == "PAID"].copy()
    paid["calendar_month"] = paid["service_date"].dt.to_period("M").dt.to_timestamp()

    out = (
        paid.merge(providers[["provider_npi", "provider_type"]], on="provider_npi", how="left")
           .groupby(["calendar_month", "provider_type"], as_index=False)
           .agg(paid_claim_count=("claim_id","count"), total_paid_amount=("paid_amount","sum"))
           .sort_values(["calendar_month","provider_type"])
    )
    print(out.head(20).to_string(index=False))
    print("\nRows:", len(out))

if __name__ == "__main__":
    main()