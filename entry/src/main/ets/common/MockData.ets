import { User, Post, Comment, VNotification } from './Models'

export const CURRENT_USER: User = {
  id: 'me', username: 'vbdog_me', displayName: 'AI探索者', avatar: '', bio: '热爱AI的独立开发者 | 分享prompt和skill | VibeCoding信徒',
  followers: 3842, following: 156, postCount: 27, level: 6, likesReceived: 12800
}

export const MOCK_USERS: User[] = [
  { id: 'u1', username: 'prompt_master', displayName: 'Prompt大师', avatar: '', bio: '分享最优质的prompt', followers: 12800, following: 89, postCount: 156, level: 9, likesReceived: 52000 },
  { id: 'u2', username: 'ai_coder', displayName: 'AI编程侠', avatar: '', bio: 'VibeCoding先行者', followers: 8900, following: 234, postCount: 89, level: 8, likesReceived: 31000 },
  { id: 'u3', username: 'design_girl', displayName: '设计小鹿', avatar: '', bio: 'AI绘画重度用户', followers: 25600, following: 67, postCount: 312, level: 10, likesReceived: 98000 },
  { id: 'u4', username: 'skill_dev', displayName: 'Skill开发者', avatar: '', bio: '专注Claude Skill开发', followers: 5200, following: 45, postCount: 42, level: 5, likesReceived: 8900 },
  { id: 'u5', username: 'vibe_studio', displayName: 'Vibe工作室', avatar: '', bio: '一人公司 | AI全栈', followers: 15800, following: 312, postCount: 203, level: 9, likesReceived: 67000 },
]

export const MOCK_POSTS: Post[] = [
  {
    id: 'p1', user: MOCK_USERS[0], title: '让GPT-4输出完美JSON的万能Prompt',
    content: '分享一个我调试了三个月的神级prompt，让GPT-4稳定输出符合schema的JSON，准确率99%以上。',
    promptText: '你是一个JSON输出引擎。请严格按以下schema输出：\n\n{\n  "analysis": "详细分析",\n  "result": "具体结果",\n  "confidence": 0.95\n}',
    category: 'prompt', tags: ['ChatGPT', 'JSON', '编程'], targetModel: 'GPT-4',
    likes: 3421, collects: 2890, shares: 566, isLiked: true, isCollected: true,
    images: [], comments: [], createdAt: '2026-06-20'
  },
  {
    id: 'p2', user: MOCK_USERS[2], title: 'Midjourney赛博朋克风格全系列咒语合集',
    content: '整理了50组赛博朋克风格的Midjourney咒语，从人物到场景全覆盖。',
    promptText: 'cyberpunk warrior in neon-lit Tokyo street, rain-soaked pavement, --ar 16:9 --stylize 1000',
    category: 'prompt', tags: ['Midjourney', '绘画', '赛博朋克'], targetModel: 'Midjourney',
    likes: 5600, collects: 4800, shares: 1200, isLiked: false, isCollected: true,
    images: [], comments: [], createdAt: '2026-06-19'
  },
  {
    id: 'p3', user: MOCK_USERS[1], title: '我的Claude Code Skill：一键生成RESTful API',
    content: '花了一周时间打磨这个Skill，输入数据模型自动生成完整的CRUD接口代码。',
    promptText: '# REST API Generator Skill\n\n输入你的数据模型，自动生成完整的CRUD接口代码，含参数校验和错误处理。',
    category: 'skill', tags: ['Claude', '编程', 'API'], targetModel: 'Claude Sonnet',
    likes: 2800, collects: 2100, shares: 890, isLiked: true, isCollected: false,
    images: [], comments: [], createdAt: '2026-06-18'
  },
  {
    id: 'p4', user: MOCK_USERS[4], title: 'VibeCoding实战：24小时用AI搭建一个电商MVP',
    content: '记录我用AI从零搭建电商MVP的全过程。不写一行代码，纯用自然语言描述需求。',
    promptText: '成果：用户系统、商品管理、购物车、管理后台\n关键经验：1.先把架构说清楚 2.模块单独开conversation 3.遇到bug直接丢给AI',
    category: 'vibe', tags: ['VibeCoding', '全栈', '电商'], targetModel: 'Claude Opus',
    likes: 8900, collects: 7500, shares: 2300, isLiked: true, isCollected: true,
    images: [], comments: [], createdAt: '2026-06-17'
  },
  {
    id: 'p5', user: MOCK_USERS[3], title: 'Claude Skill开发完全指南：从入门到精通',
    content: '经过50+个Skill的开发经验，总结出这份完整指南。',
    promptText: '# Skill开发最佳实践\n1.明确输入输出格式 2.提供正反示例 3.设置边界条件 4.保持简洁',
    category: 'tutorial', tags: ['Claude', 'Skill', '教程'], targetModel: 'Claude Opus',
    likes: 1800, collects: 1600, shares: 450, isLiked: false, isCollected: false,
    images: [], comments: [], createdAt: '2026-06-16'
  },
  {
    id: 'p6', user: MOCK_USERS[0], title: '产品经理必备：需求文档自动生成Prompt',
    content: '从一句话需求直接输出专业的产品需求文档。',
    promptText: '你是一位资深产品经理。请根据需求生成PRD文档：\n1.产品概述 2.用户故事 3.功能需求P0/P1/P2 4.交互流程 5.数据埋点 6.成功指标',
    category: 'prompt', tags: ['产品经理', 'ChatGPT', 'PRD'], targetModel: 'GPT-4o',
    likes: 4500, collects: 3800, shares: 1200, isLiked: false, isCollected: false,
    images: [], comments: [], createdAt: '2026-06-15'
  },
  {
    id: 'p7', user: MOCK_USERS[2], title: 'AI视频生成：Sora提示词实战技巧',
    content: '分享Sora视频生成的核心技巧，包含20个高质量提示词模板。',
    promptText: 'A cinematic drone shot flying through a futuristic city at golden hour, volumetric lighting, photorealistic, 8K',
    category: 'tutorial', tags: ['视频', 'Sora', 'AI'], targetModel: 'Sora',
    likes: 6700, collects: 5200, shares: 3400, isLiked: true, isCollected: false,
    images: [], comments: [], createdAt: '2026-06-14'
  },
  {
    id: 'p8', user: MOCK_USERS[1], title: '我用AI做了一个月副业，赚了5000块',
    content: 'VibeCoding真实案例：利用AI开发小工具和自动化脚本，一个月副业收入5000+。',
    promptText: '工具：Excel自动化(Python+AI)、网页爬虫、PPT自动生成、小程序模板\n定价：50-500元/单',
    category: 'vibe', tags: ['VibeCoding', '副业', '赚钱'], targetModel: '通用',
    likes: 12000, collects: 9800, shares: 5600, isLiked: true, isCollected: true,
    images: [], comments: [], createdAt: '2026-06-13'
  },
]

export const MOCK_COMMENTS: Record<string, Comment[]> = {
  'p1': [
    { id: 'c1', postId: 'p1', user: MOCK_USERS[1], content: '太好用了！格式完全正确！', likes: 234, createdAt: '06-21', replyTo: '', replies: [
      { id: 'c1r1', postId: 'p1', user: MOCK_USERS[0], content: '感谢反馈！后续会更新更多模板', likes: 56, createdAt: '06-21', replyTo: 'c1', replies: [], liked: false }
    ], liked: false },
    { id: 'c2', postId: 'p1', user: MOCK_USERS[3], content: '建议加一个JSONL模式', likes: 89, createdAt: '06-20', replyTo: '', replies: [], liked: false },
  ],
  'p2': [
    { id: 'c3', postId: 'p2', user: MOCK_USERS[0], content: '这个合集太全了！赛博朋克风格直接拿来用', likes: 178, createdAt: '06-19', replyTo: '', replies: [], liked: false },
    { id: 'c3r1', postId: 'p2', user: MOCK_USERS[2], content: '刚用了一组做海报，效果炸裂！', likes: 67, createdAt: '06-19', replyTo: '', replies: [], liked: false },
  ],
  'p3': [
    { id: 'c4', postId: 'p3', user: MOCK_USERS[2], content: '太强了！能不能出Python版？', likes: 156, createdAt: '06-19', replyTo: '', replies: [], liked: false },
  ],
  'p4': [
    { id: 'c5', postId: 'p4', user: MOCK_USERS[3], content: 'VibeCoding真的是未来！', likes: 312, createdAt: '06-18', replyTo: '', replies: [], liked: false },
    { id: 'c5r1', postId: 'p4', user: MOCK_USERS[4], content: '24小时一个MVP，太震撼了', likes: 98, createdAt: '06-17', replyTo: '', replies: [], liked: false },
  ],
  'p5': [
    { id: 'c7', postId: 'p5', user: MOCK_USERS[0], content: '照着指南写了第一个Skill，真的有用！', likes: 123, createdAt: '06-13', replyTo: '', replies: [], liked: false },
  ],
  'p6': [
    { id: 'c9', postId: 'p6', user: MOCK_USERS[1], content: '产品经理看完直呼内行', likes: 89, createdAt: '06-15', replyTo: '', replies: [], liked: false },
  ],
  'p7': [
    { id: 'c10', postId: 'p7', user: MOCK_USERS[4], content: 'Sora真的太强了，这20个模板够用一年', likes: 234, createdAt: '06-14', replyTo: '', replies: [], liked: false },
    { id: 'c10r1', postId: 'p7', user: MOCK_USERS[2], content: '建议加一个分镜脚本的模板', likes: 45, createdAt: '06-14', replyTo: '', replies: [], liked: false },
  ],
  'p8': [
    { id: 'c8', postId: 'p8', user: MOCK_USERS[2], content: '我也是靠AI做副业！', likes: 567, createdAt: '06-14', replyTo: '', replies: [], liked: false },
  ],
}

export const MOCK_NOTIFICATIONS: VNotification[] = [
  { id: 'n1', type: 'like', fromUser: MOCK_USERS[2], postId: 'p1', content: '赞了你的Prompt', read: false, createdAt: '2分钟前' },
  { id: 'n2', type: 'collect', fromUser: MOCK_USERS[1], postId: 'p4', content: '收藏了你的分享', read: false, createdAt: '15分钟前' },
  { id: 'n3', type: 'comment', fromUser: MOCK_USERS[3], postId: 'p1', content: '评论了你的Prompt', read: false, createdAt: '1小时前' },
  { id: 'n4', type: 'follow', fromUser: MOCK_USERS[4], postId: '', content: '关注了你', read: true, createdAt: '2小时前' },
  { id: 'n5', type: 'reply', fromUser: MOCK_USERS[0], postId: 'p1', content: '回复了你的评论', read: true, createdAt: '3小时前' },
  { id: 'n6', type: 'like', fromUser: MOCK_USERS[0], postId: 'p8', content: '赞了你的Vibe分享', read: true, createdAt: '昨天' },
]

export const MOCK_SEARCH_HISTORY: string[] = ['JSON prompt', 'Midjourney', 'Claude Skill', 'VibeCoding', 'AI副业']
