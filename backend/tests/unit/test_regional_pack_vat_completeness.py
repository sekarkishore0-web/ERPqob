# DDC-CWICR-OE: DataDrivenConstruction · OpenConstructionERP
# Copyright (c) 2026 Artem Boiko / DataDrivenConstruction
"""India regional-pack VAT configuration checks."""

from decimal import Decimal

from app.modules.india_pack.config import PACK_CONFIG as IN_CFG


def test_india_pack_declares_vat_rates() -> None:
    assert "vat_rates" in IN_CFG


def test_india_standard_gst_rate_is_18_percent() -> None:
    rates = IN_CFG["vat_rates"]["IN"]
    assert rates["standard"] == Decimal("0.18")


def test_india_gst_rates_are_decimal_and_in_range() -> None:
    for kind, rate in IN_CFG["vat_rates"]["IN"].items():
        assert isinstance(rate, Decimal), f"{kind} must be Decimal"
        assert Decimal("0.00") <= rate <= Decimal("0.50")
