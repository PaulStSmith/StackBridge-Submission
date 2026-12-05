# Offline tokenizer provenance

The compressed o200k_base vocabulary is the unmodified public OpenAI rank data,
compressed deterministically for distribution. Decompressed SHA-256:
446a9538cb6c348e3516120d7c08b09f57c36495e2acfffe59a5bf8b0cfb1a2d.

Source: https://openaipublic.blob.core.windows.net/encodings/o200k_base.tiktoken
Checksum and Unicode pattern: https://github.com/openai/tiktoken/blob/main/tiktoken_ext/openai_public.py
GPT-5 family encoding mapping: https://github.com/openai/tiktoken/blob/main/tiktoken/model.py
Reference test counts: https://developers.openai.com/cookbook/examples/how_to_count_tokens_with_tiktoken
License: OPENAI-LICENSE.txt (MIT).

The small pure-Elixir BPE engine is adapted from tiktokenex 0.1.0:
https://hex.pm/packages/tiktokenex/0.1.0 and https://github.com/phiat/tiktokenex .
Its MIT notice is ENGINE-LICENSE.txt. Added function-clause comments and changed
module namespace; merge behavior is preserved. Vendoring only this engine avoids
an upstream application startup task that requires both unbundled vocabularies,
additional native dependencies and runtime downloads. No tokenizer package is
required in Mix and no Python is needed in the application container.

The app counts ordinary text only, including control-token-looking strings as
ordinary input. The full serialized request is counted with a 512-token framing
margin; this is an admission estimate, not exact Azure billable usage. Missing or
corrupt vocabulary blocks paid inference. The separate byte ceiling and spend
reservations remain in force even if token estimates differ from Azure's count.

Unbroken regex chunks above 1,024 bytes use their byte length as a conservative
token upper bound, avoiding quadratic BPE work without undercounting input.
