"""Validate regular and split guidance against a recorded core request."""


def prompt_matches(request, payload):
    prompt = request["system_prompt"]
    intro, _, guidance = prompt.partition("\n\n")
    items = payload.get("input", [])
    developers = [item for item in items if item.get("role") == "developer"]
    if not request.get("developer_guidance") or not guidance:
        return payload.get("instructions") == prompt and not developers
    expected = {"role": "developer", "content": [{"type": "input_text", "text": guidance}]}
    return (request.get("model") == "gpt-6.3-astra"
            and payload.get("instructions") == intro
            and developers == [expected] and items[0] == expected)
