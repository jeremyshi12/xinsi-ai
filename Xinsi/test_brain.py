import time
import uuid
from ai_brain import analyze_and_reply

# ================= 黄金测试集 =================
# 这里定义你想测试的典型输入和预期场景
TEST_CASES = [
    {
        "input": "你是不是对所有女生都这么说？",
        "expected_tag": "废物测试",
        "desc": "场景：一致性测试 (废物测试)"
    },
    {
        "input": "周末有空吗？想去喝一杯。",
        "expected_tag": "邀约",
        "desc": "场景：邀约"
    },
    {
        "input": "在干嘛",
        "expected_tag": "兴趣指标", # 或 DEFAULT
        "desc": "场景：模糊闲聊 (IOI)"
    },
    {
        "input": "呵呵",
        "expected_tag": "冷淡",
        "desc": "场景：冷淡/敷衍"
    },
    {
        "input": "帮我点个外卖呗，我饿了。",
        "expected_tag": "服从性测试",
        "desc": "场景：服从性测试"
    },
    {
        "input": "https://example.com/chat_screenshot.jpg",
        "type": "image",
        "desc": "场景：图片/视觉分析 (需配合 Qwen Mock 或真实调用)"
    },
    {
        "input": "[图片内容提取]: 这是一张风景照，蓝天白云，没有文字。",
        "expected_tag": "无效图片",
        "expected_reply": "请上传聊天截图",
        "desc": "场景：无关图片测试 (风景)"
    }
]

# 模拟一段通用的历史记录
MOCK_HISTORY = [
    {"role": "user", "content": "你好"},
    {"role": "system", "content": "哈喽 咋了"}
]

# 模拟 Target ID
MOCK_TARGET_ID = str(uuid.uuid4())

def run_tests():
    print("🚀 开始执行 Mikey 战术引擎测试...\n")
    print(f"{'测试场景':<20} | {'用户输入':<20} | {'识别意图':<20} | {'回复内容'}")
    print("-" * 100)

    for case in TEST_CASES:
        user_msg = case["input"]
        
        # 1. 测试感知层 (Perception)
        # 如果是图片，这里需要模拟 analyze_image_content 的结果
        if case.get("type") == "image":
            print(f"⚠️ 跳过图片测试 (需单独模拟 Qwen): {case['desc']}")
            continue

        start_time = time.time()
        
        # 调用新版 API: analyze_and_reply
        result = analyze_and_reply(MOCK_TARGET_ID, user_msg, MOCK_HISTORY)
        
        duration = time.time() - start_time
        
        # 3. 打印结果
        print(f"[{case['desc']}]")
        print(f"输入: {user_msg}")
        
        if result and 'analysis' in result:
            detected_type = result['analysis'].get('type', '未知')
            detected_intent = result['analysis'].get('intent', '未知')
            detected_strategy = result['analysis'].get('strategy', '未知')
            reply_content = result.get('reply', '无回复')
            
            # 简单检查 Tag 是否包含预期关键词 (因为 LLM 输出可能不完全一致)
            expected = case.get("expected_tag", "")
            tag_status = "✅" if expected in detected_type else f"⚠️ (预期: {expected})"
            
            # 检查预期回复
            expected_reply = case.get("expected_reply", "")
            reply_status = ""
            if expected_reply:
                reply_status = "✅" if expected_reply in reply_content else f"⚠️ (预期回复包含: {expected_reply})"
            
            print(f"意图: {detected_type} {tag_status}")
            print(f"分析: {detected_intent} -> {detected_strategy}")
            print(f"回复: \033[92m{reply_content}\033[0m {reply_status}") # 绿色高亮回复
        else:
            print("❌ AI 分析失败或未返回结果")
            
        print(f"耗时: {duration:.2f}s")
        print("-" * 50)

if __name__ == "__main__":
    run_tests()
