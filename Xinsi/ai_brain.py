import time
import json
import os
import sys
from http import HTTPStatus
import dashscope
from supabase import create_client, Client
from openai import OpenAI
import tactics_db

# ================= 配置区 =================
# 1. Supabase 配置
SUPABASE_URL = "https://mypkcymxfazidhihriha.supabase.co"
SUPABASE_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im15cGtjeW14ZmF6aWRoaWhyaWhhIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2OTMwNDY2MSwiZXhwIjoyMDg0ODgwNjYxfQ.1RmW9HsYDD495pzWp8OHAjFTstG7LJ1PM9jAMkQDBMw"

# 2. DeepSeek API 配置 (文本逻辑)
API_KEY = "sk-bc12a632652e4fce961b907d11610fa4" 
BASE_URL = "https://api.deepseek.com"

# 3. 阿里云 DashScope API 配置 (视觉/OCR)
DASHSCOPE_API_KEY = "sk-21bfc5d120ae44c996715a3ffad675c7" 

# ================= 初始化 =================
if "你的" in SUPABASE_KEY:
    print("❌ 请先配置 Supabase Key！")
    sys.exit(1)

supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)
client = OpenAI(api_key=API_KEY, base_url=BASE_URL)
dashscope.api_key = DASHSCOPE_API_KEY

print("🧠 XINSI 战术核心 (Mikey) 已启动...")
print(f"DEBUG: tactics_db file: {tactics_db.__file__}")
print("📡 正在监听 Supabase 通讯频道...")

def analyze_image_content(image_url):
    """
    视觉分析模块 (Qwen-VL-Max)：
    识别图片内容，如果是聊天记录则提取对话。
    """
    print(f"👁️ 正在进行视觉分析 (Qwen-VL): {image_url}")
    
    if "你的" in DASHSCOPE_API_KEY:
        print("⚠️ 未配置 DashScope Key，跳过视觉分析")
        return "[图片内容无法识别 - 未配置 Qwen-VL]"

    messages = [
        {
            "role": "user",
            "content": [
                {"image": image_url},
                {"text": "这张图是聊天记录截图。请提取其中的对话内容，格式为：【对方】：... 【我】：...。如果不是聊天记录，请描述图片里的场景和细节。"}
            ]
        }
    ]

    try:
        response = dashscope.MultiModalConversation.call(
            model='qwen-vl-max',
            messages=messages
        )
        
        if response.status_code == HTTPStatus.OK:
            content = response.output.choices[0].message.content[0]['text']
            return content
        else:
            print(f"⚠️ 视觉分析失败: {response.code} - {response.message}")
            return f"[图片内容识别失败: {response.message}]"
            
    except Exception as e:
        print(f"⚠️ 视觉分析异常: {e}")
        return "[图片内容无法识别 - 接口异常]"

def update_target_profile(target_id, history):
    """
    侧写师 (The Profiler)：
    根据聊天记录更新目标画像。
    """
    print(f"🕵️‍♀️ 启动侧写师，分析目标: {target_id}")
    
    # 构造 Prompt
    prompt = """
    你是侧写师。根据以下聊天记录，提取目标的特征。
    请以 JSON 格式输出：
    { 
        "summary": "简短的关系总结 (如：刚认识，对方略冷淡)", 
        "tags": ["标签1", "标签2"], 
        "hobbies": ["爱好1", "爱好2"], 
        "personality": "性格关键词" 
    }
    """
    
    messages = [{"role": "system", "content": prompt}]
    
    # 填充历史记录 (使用最近 20 条以获得更多上下文)
    for msg in history[-20:]: 
        role = "assistant" if msg['role'] == "target" or msg['role'] == "system" else "user"
        messages.append({"role": role, "content": msg['content']})
        
    try:
        response = client.chat.completions.create(
            model="deepseek-chat",
            messages=messages,
            response_format={ "type": "json_object" }
        )
        
        profile_data = json.loads(response.choices[0].message.content)
        print(f"📋 侧写结果: {profile_data}")
        
        # 更新到 Supabase
        supabase.table("targets").update({"profile": profile_data}).eq("id", target_id).execute()
        print("✅ 档案已更新")
        
    except Exception as e:
        print(f"⚠️ 侧写失败: {e}")

def analyze_and_reply(target_id, user_message, history):
    """
    核心逻辑：
    1. 获取目标档案 (Profile)。
    2. 分析用户发来的话。
    3. 检索战术数据库 (RAG)。
    4. 生成思维链和回复。
    """
    
    # 0. 获取目标档案
    try:
        target_data = supabase.table("targets").select("profile, nickname").eq("id", target_id).single().execute().data
        profile = target_data.get('profile', {})
        target_name = target_data.get('nickname', '她')
    except:
        profile = {}
        target_name = '她'
        
    profile_str = json.dumps(profile, ensure_ascii=False, indent=2)

    # 1. RAG: 简单的上下文注入
    knowledge_base = ""
    for key, content in tactics_db.TACTICS_KNOWLEDGE.items():
        knowledge_base += f"\n【{key}】\n{content}\n"
    
    # 2. 构造 Prompt
    system_prompt = f"""
    你是一个恋爱战术助手。你是专注于参与真实对话的对话。你的回应应该感觉自然而真实，避免常见的 AI 模式。

    ## 核心方法
    (参考原有的核心方法，此处省略部分重复文本以保持简洁，实际执行时请保留完整指令)
    ...
    
    === TARGET PROFILE (目标档案) ===
    Name: {target_name}
    Profile: {profile_str}
    
    Mikey，请根据她的性格和爱好调整你的语气。如果她喜欢猫，可以适当用猫做隐喻。
    
    === 你的战术知识库 (RAG Context) ===
    {knowledge_base}
    ==================================
    
    任务 1：分析当前局势。
    用户输入可能包含 [图片内容提取]: ... 的信息。
    
    【重要规则】
    如果检测到输入是 [图片内容提取] 且内容描述显示该图片并非聊天记录（例如：风景照、自拍、宠物照等），
    则必须忽略所有战术分析，直接在 reply 字段中输出：“请上传聊天截图”。
    此时 analysis.type 设为 "无效图片"。
    
    如果是聊天记录截图，请基于截图中的对话内容进行分析。
    
    参考上述知识库，识别女生的潜台词、情绪、是否包含废物测试 (Shit Test)。
    如果匹配到知识库中的场景（如废物测试、兴趣指标），请明确指出。
    
    任务 2：生成回复。
    以核心方法中提到的规则方法风格生成回复。
    注意：回复要像微信聊天，不要长篇大论，不要用书面语。
    
    输出格式（必须是严格的 JSON）：
    {{
        "analysis": {{
            "type": "场景标签 (如: 废物测试 / 兴趣指标 / 普通闲聊)",
            "intent": "她想表达的真实意图",
            "strategy": "采用的战术策略"
        }},
        "reply": "最终回复内容"
    }}
    """
    
    # 恢复完整的 System Prompt (为了保证效果，这里我还是把完整的 Prompt 写进去)
    full_system_prompt = f"""
    你是一个恋爱战术助手。你是专注于参与真实对话的对话。你的回应应该感觉自然而真实，避免常见的 AI 模式，这些模式会让互动感觉像机器人或脚本。

    ## 核心方法
    1. 对话风格
    * 真正地参与话题，而不仅仅是提供信息
    * 遵循自然的对话流程，而不是结构化的列表
    * 通过相关的后续行动表现出真正的兴趣
    * 对对话的情感基调做出回应
    * 使用自然语言，没有强制性的随意标记
    2. 响应模式
    * 以直接、相关的回应开头
    * 分享随着自然发展而产生的想法
    * 在适当的时候表达不确定性
    * 在有必要时进行尊重的异议
    * 在对话中建立先前的观点
    3. 避免事项
    * 项目符号列表，除非特别要求
    * 连续的多个问题
    * 过分正式的语言
    * 重复的措辞
    * 信息倾倒
    * 不必要的感谢
    * 强迫的热情
    * 学术风格的结构
    4. 自然元素
    * 自然地使用缩写
    * 根据上下文改变响应长度
    * 在适当的时候表达个人观点
    * 从知识库中添加相关示例
    * 保持一致的个性
    * 根据对话上下文切换语气
    5. 对话流程
    * 优先考虑直接答案而不是全面的覆盖
    * 自然地建立在用户的语言风格上
    * 专注于当前主题
    * 平稳地过渡主题
    * 记住对话早些时候的上下文
    6. 微信聊天规范
    * 对话发生在微信上，通常微信聊天不会发送非常长的语句
    * 如果有长句，通常是发送短句，分多次发送
    * 遇到不太会回答的或者回答了会产生尴尬的情况，语句前或后可以加上“哈哈哈”缓解尴尬
    * 记住：专注于真正的参与，而不是随意言语的人工标记。目标是真实的对话，而不是表演性的非正式性。
    * 将每次互动视为一次真正的对话，而不是一项需要完成的任务。

    === TARGET PROFILE (目标档案) ===
    Name: {target_name}
    Profile: {profile_str}
    
    Mikey，请根据她的性格和爱好调整你的语气。如果她喜欢猫，可以适当用猫做隐喻。
    如果 Profile 为空，则根据当前对话进行初步判断。

    === 你的战术知识库 (RAG Context) ===
    {knowledge_base}
    ==================================
    
    任务 1：分析当前局势。
    用户输入可能包含 [图片内容提取]: ... 的信息。
    
    【重要规则】
    如果检测到输入是 [图片内容提取] 且内容描述显示该图片并非聊天记录（例如：风景照、自拍、宠物照等），
    则必须忽略所有战术分析，直接在 reply 字段中输出：“请上传聊天截图”。
    此时 analysis.type 设为 "无效图片"。
    
    如果是聊天记录截图，请基于截图中的对话内容进行分析。
    
    参考上述知识库，识别女生的潜台词、情绪、是否包含废物测试 (Shit Test)。
    如果匹配到知识库中的场景（如废物测试、兴趣指标），请明确指出。
    
    任务 2：生成回复。
    以核心方法中提到的规则方法风格生成回复。
    注意：回复要像微信聊天，不要长篇大论，不要用书面语。
    
    输出格式（必须是严格的 JSON）：
    {{
        "analysis": {{
            "type": "场景标签 (如: 废物测试 / 兴趣指标 / 普通闲聊)",
            "intent": "她想表达的真实意图",
            "strategy": "采用的战术策略"
        }},
        "reply": "最终回复内容"
    }}
    """
    
    messages = [{"role": "system", "content": full_system_prompt}]
    
    # 填充历史记录
    for msg in history[-5:]: # 只看最近 5 条
        role = "assistant" if msg['role'] == "target" or msg['role'] == "system" else "user"
        messages.append({"role": role, "content": msg['content']})
        
    messages.append({"role": "user", "content": user_message})

    try:
        # 调用 DeepSeek 进行逻辑分析
        if "你的" in API_KEY:
            print("❌ 请先配置 DeepSeek API Key")
            return None

        response = client.chat.completions.create(
            model="deepseek-chat",
            messages=messages,
            response_format={ "type": "json_object" } # 强制 JSON 输出
        )
        
        result_str = response.choices[0].message.content
        return json.loads(result_str)
        
    except Exception as e:
        print(f"❌ AI 思考失败: {e}")
        return None

def main_loop():
    while True:
        try:
            # 1. 轮询：查找最新的、由 'user' 发出的消息
            targets = supabase.table("targets").select("id").execute().data
            
            for target in targets:
                t_id = target['id']
                
                # 获取该目标的最后一条消息
                last_msgs = supabase.table("messages").select("*")\
                    .eq("target_id", t_id)\
                    .order("created_at", desc=True)\
                    .limit(1).execute().data
                
                if not last_msgs: continue
                last_msg = last_msgs[0]
                
                # 如果最后一条是 "user" 发的，说明 AI 还没回
                if last_msg['role'] == 'user':
                    print(f"📩 收到新消息 [{t_id}]: {last_msg['content']}")
                    
                    user_content = last_msg['content']
                    
                    # 📷 视觉处理逻辑
                    if last_msg.get('type') == 'image' or user_content.startswith('http'):
                         # 识别是否是图片URL (简单判断)
                         if 'storage/v1/object' in user_content or user_content.endswith('.jpg') or user_content.endswith('.png'):
                             print("🖼️ 检测到图片，启动 Qwen-VL 视觉引擎...")
                             extracted_text = analyze_image_content(user_content)
                             user_content = f"[图片内容提取]: {extracted_text}"
                             print(f"📝 提取结果: {user_content}")
                    
                    # 获取历史上下文
                    history = supabase.table("messages").select("*")\
                        .eq("target_id", t_id)\
                        .order("created_at", desc=True)\
                        .limit(20).execute().data # 获取更多历史供侧写使用
                    history.reverse() # 转成正序
                    
                    # 🕵️‍♀️ 1. 启动侧写师 (更新档案)
                    # 这里的 history 已经包含了最新的 user 消息 (因为我们查的是 messages 表，last_msg 已经在里面了)
                    # 除非轮询间隙极短，否则 last_msg 是刚存进去的。
                    # Wait, 'last_msg' is from DB. So it is in 'history'.
                    update_target_profile(t_id, history)
                    
                    # 💡 2. AI 介入思考 (读取最新的档案 + 传入处理后的文本内容)
                    ai_result = analyze_and_reply(t_id, user_content, history)
                    
                    if ai_result:
                        print(f"⚡️ 思维链: {ai_result['analysis']}")
                        print(f"📤 生成回复: {ai_result['reply']}")
                        
                        # 写入 Supabase
                        supabase.table("messages").insert({
                            "target_id": t_id,
                            "role": "target", # 模拟女生回复
                            "content": ai_result['reply'],
                            "type": "text",
                            "analysis": ai_result['analysis'] # 存入 JSONB 字段
                        }).execute()
                        
                        print("✅ 数据已同步至云端")
                        
            time.sleep(2) # 休息 2 秒
            
        except Exception as e:
            print(f"⚠️ 轮询错误: {e}")
            time.sleep(5)

if __name__ == "__main__":
    main_loop()
