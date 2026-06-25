@Observed export class User {
  id: string = ''; username: string = ''; displayName: string = ''; avatar: string = ''; bio: string = ''
  followers: number = 0; following: number = 0; postCount: number = 0; level: number = 1; likesReceived: number = 0
}

@Observed export class Comment {
  id: string = ''; postId: string = ''; user: User = new User(); content: string = ''; likes: number = 0
  createdAt: string = ''; replyTo: string = ''; replies: Comment[] = []; liked: boolean = false
}

@Observed export class Post {
  id: string = ''; user: User = new User(); title: string = ''; content: string = ''
  promptText: string = ''; category: string = 'prompt'; tags: string[] = []; images: string[] = []
  targetModel: string = '通用'; likes: number = 0; collects: number = 0; shares: number = 0
  comments: Comment[] = []; isLiked: boolean = false; isCollected: boolean = false
  createdAt: string = ''
}

@Observed export class VNotification {
  id: string = ''; type: string = ''; fromUser: User = new User(); postId: string = ''
  content: string = ''; read: boolean = false; createdAt: string = ''
}

export class SearchHistory { query: string = ''; time: number = Date.now() }
