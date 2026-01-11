import json
import os
import random

# 1) 直接读取原始 JSON 文件（list of dicts）
DATA_FILES = [
    "/Users/jeremyshi/Desktop/XINSI/training_sets/展示价值.json",
    "/Users/jeremyshi/Desktop/XINSI/training_sets/废物测试.json",
    "/Users/jeremyshi/Desktop/XINSI/training_sets/开场白.json",
    "/Users/jeremyshi/Desktop/XINSI/training_sets/拉升感情(长期关系).json",
    "/Users/jeremyshi/Desktop/XINSI/training_sets/框架博弈.json",
    "/Users/jeremyshi/Desktop/XINSI/training_sets/邀约.json",
]

# 如果 source 缺失，按数据组自动打标
SOURCE_MAP = {
    "开场白": "Opener",
    "邀约": "Invitation",
    "展示价值": "Display Value",
    "框架博弈": "Frame Game",
    "拉升感情(长期关系)": "Long-Term Rapport",
    "废物测试": "Shit Test",
}


def normalize_entry(entry, dataset_label, entry_index):
    instruction = None
    source = None

    for key, value in entry.items():
        if "instruction" in key:
            instruction = value
        elif key == "source":
            source = value

    normalized = {
        "instruction": instruction,
        "input": entry.get("input", ""),
        "output": entry.get("output", ""),
    }

    if source:
        normalized["source"] = source
    else:
        normalized["source"] = SOURCE_MAP.get(dataset_label, dataset_label)

    missing_fields = [k for k in ("instruction", "input", "output") if not normalized.get(k)]
    if missing_fields:
        raise ValueError(
            f"Missing {missing_fields} in dataset '{dataset_label}' entry #{entry_index}"
        )

    return normalized


def main():
    all_data = []

    for file_path in DATA_FILES:
        if not os.path.exists(file_path):
            raise FileNotFoundError(f"File not found: {file_path}")

        dataset_label = os.path.splitext(os.path.basename(file_path))[0]
        with open(file_path, "r", encoding="utf-8") as f:
            dataset = json.load(f)

        if not isinstance(dataset, list):
            raise ValueError(f"Dataset is not a list in file: {file_path}")

        for idx, entry in enumerate(dataset, start=1):
            if not isinstance(entry, dict):
                raise ValueError(
                    f"Entry is not a dict in dataset '{dataset_label}' entry #{idx}"
                )
            all_data.append(normalize_entry(entry, dataset_label, idx))

    output_file = "mikey_complete_train.json"
    with open(output_file, "w", encoding="utf-8") as f:
        json.dump(all_data, f, ensure_ascii=False, indent=2)

    print(f"Total records: {len(all_data)}")
    if all_data:
        sample = random.choice(all_data)
        print("Random sample:")
        print(json.dumps(sample, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
