#!/usr/bin/env python3
"""Validate the public NovaGram development configuration template."""
import json
from pathlib import Path

path = Path("build-system/novagram-development-configuration.template.json")
data = json.loads(path.read_text(encoding="utf-8"))

required = {
    "bundle_id", "api_id", "api_hash", "team_id", "is_internal_build",
    "is_appstore_build", "appstore_id", "app_specific_url_scheme",
    "premium_iap_product_id", "enable_siri", "enable_icloud",
}
missing = sorted(required - data.keys())
if missing:
    raise SystemExit(f"Missing required configuration keys: {', '.join(missing)}")

for key in ("api_id", "api_hash", "team_id"):
    value = str(data[key])
    if not value.startswith("REPLACE_WITH_"):
        raise SystemExit(f"{key} must remain a placeholder in the committed template")

if data["bundle_id"] == "ph.telegra.Telegraph":
    raise SystemExit("Telegram bundle identifier must not be used by NovaGram")
if str(data["appstore_id"]) == "686449807":
    raise SystemExit("Telegram App Store ID must not be used by NovaGram")
if data["is_appstore_build"] not in (False, "false"):
    raise SystemExit("The development template must not enable App Store distribution")
if data["app_specific_url_scheme"] != "novagram":
    raise SystemExit("NovaGram must use its own URL scheme")

print("NovaGram development configuration template: OK (placeholders only)")
