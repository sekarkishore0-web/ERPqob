"""India-only distribution guards for backend market registries."""

from app.core.marketplace import MARKETPLACE_MODULES, get_marketplace_catalog
from app.modules.costs.base_registry import BASE_FAMILIES, iter_variants


def test_cost_base_registry_exposes_india_in_inr_and_english_only() -> None:
    variants = list(iter_variants())
    assert variants
    assert all(variant.currency == "INR" for variant in variants)
    assert all(variant.lang_code == "en" for variant in variants)
    assert all(variant.flag == "in" for variant in variants)
    assert {variant.region for variant in variants} == {"HI_MUMBAI"}
    assert {family.key for family in BASE_FAMILIES} == {"global"}


def test_marketplace_exposes_no_foreign_market_catalogues() -> None:
    modules = MARKETPLACE_MODULES
    assert {module.id for module in modules if module.category == "cost_database"} == {
        "cwicr-hi-mumbai"
    }
    assert {module.id for module in modules if module.category == "resource_catalog"} == {
        "catalog-hi-mumbai"
    }
    assert {module.id for module in modules if module.category == "vector_index"} == {
        "vector-hi-mumbai"
    }
    assert not any(module.category == "demo_project" for module in modules)


def test_marketplace_api_uses_the_same_india_only_registry() -> None:
    catalog = get_marketplace_catalog()
    market_entries = [
        entry for entry in catalog
        if entry["category"] in {"cost_database", "resource_catalog", "vector_index"}
    ]
    assert {entry["id"] for entry in market_entries} == {
        "cwicr-hi-mumbai", "catalog-hi-mumbai", "vector-hi-mumbai"
    }
