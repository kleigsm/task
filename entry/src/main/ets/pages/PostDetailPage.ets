import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_RED, C_COLLECT, C_BLUE, C_BORDER, C_GLASS,
  S_XS, S_SM, S_MD, S_LG, S_XL, R_MD, R_LG, F_CAPT, F_SM, F_BODY, F_LG, F_H2, TARGET_MODELS } from '../common/Constants'
import { Post, Comment, User } from '../common/Models'
import { UserManager } from '../common/UserManager'
import { MOCK_POSTS, MOCK_COMMENTS } from '../common/MockData'
import { api } from '../common/ApiClient'
import router from '@ohos.router'
import { pasteboard } from '@kit.BasicServicesKit'
import { promptAction } from '@kit.ArkUI'

function avatarColor(name: string): string {
  let hash = 0
  for (let i = 0; i < name.length; i++) { hash = name.charCodeAt(i) + ((hash << 5) - hash) }
  let colors = ['#FF6B6B','#4ECDC4','#45B7D1','#96CEB4','#FFEAA7','#DDA0DD','#98D8C8','#F7DC6F','#BB8FCE','#85C1E9']
  return colors[Math.abs(hash) % colors.length]
}

@Entry @Component struct PostDetailPage {
  @State post: Post = new Post()
  @State comments: Comment[] = []
  @State commentText: string = ''
  @State showCommentInput: boolean = false
  @State replyToCommentId: string = ''
  @State replyToUserName: string = ''
  @State isLiked: boolean = false
  @State isCollected: boolean = false
  @State likes: number = 0
  @State collects: number = 0
  @State isEditing: boolean = false
  @State editTitle: string = ''
  @State editContent: string = ''
  @State editPrompt: string = ''
  private postId: string = ''
  private myUserId: string = UserManager.getInstance().getCurrentUser().id

  isMyPost(): boolean {
    return this.post.user && this.post.user.id === this.myUserId
  }

  startEdit(): void {
    this.editTitle = this.post.title
    this.editContent = this.post.content
    this.editPrompt = this.post.promptText
    this.isEditing = true
  }

  saveEdit(): void {
    if (!this.editTitle.trim()) return
    this.post.title = this.editTitle.trim()
    this.post.content = this.editContent.trim()
    this.post.promptText = this.editPrompt.trim()
    // Sync to MOCK_POSTS
    let ex = MOCK_POSTS.findIndex((x: Post) => x.id === this.post.id)
    if (ex > -1) MOCK_POSTS[ex] = this.post
    this.isEditing = false
  }

  cancelEdit(): void {
    this.isEditing = false
  }

  getRelatedPosts(): Post[] {
    if (this.post.tags.length === 0) return []
    return MOCK_POSTS.filter((p: Post) =>
      p.id !== this.postId && p.tags.some((t: string) => this.post.tags.indexOf(t) > -1)
    ).slice(0, 3)
  }

  aboutToAppear(): void {
    UserManager.getInstance().onDetailPage = this
    let params = router.getParams() as Record<string, Object>
    if (params && params['postId']) {
      this.postId = params['postId'] as string
      api.onMessage((type: string, data: Record<string, Object>) => {
        if (type === 'post:detail' && data['post']) {
          let p = data['post'] as Post
          // Sync into MOCK_POSTS
          let ex = MOCK_POSTS.findIndex((x: Post) => x.id === p.id)
          if (ex > -1) { MOCK_POSTS[ex] = p } else { MOCK_POSTS.unshift(p) }
          this.post = p; this.isLiked = p.isLiked; this.isCollected = p.isCollected
          this.likes = p.likes; this.collects = p.collects
          this.comments = p.comments || []
          this.syncFollowState()
        }
        if (type === 'post:like_result' && (data['postId'] as string) === this.postId) {
          this.likes = data['likes'] as number; this.isLiked = data['isLiked'] as boolean
        }
        if (type === 'post:collect_result' && (data['postId'] as string) === this.postId) {
          this.collects = data['collects'] as number; this.isCollected = data['isCollected'] as boolean
        }
        if (type === 'post:comment_result' && data['comment']) {
          this.comments = [data['comment'] as Comment, ...this.comments]
        }
        if (type === 'user:follow_result') { /* state updated in UserManager */ }
      })
      if (api.isConnected()) {
        api.fetchPost(this.postId)
      } else {
        // Offline fallback
        let p = MOCK_POSTS.find((x: Post) => x.id === this.postId)
        if (p) {
          this.post = p; this.isLiked = p.isLiked; this.isCollected = p.isCollected
          this.likes = p.likes; this.collects = p.collects
          this.syncFollowState()
          let c = MOCK_COMMENTS[this.postId]
          if (c) this.comments = [...c]
        }
      }
    }
  }

  @State likeScale: number = 1
  @State collectScale: number = 1
  @State isFollowingAuthor: boolean = false
  @StorageLink('profileVersion') @Watch('onProfileChanged') _pv: number = 0

  syncFollowState(): void {
    if (this.post && this.post.user) {
      this.isFollowingAuthor = UserManager.getInstance().isUserFollowed(this.post.user.id)
      this.isLiked = UserManager.getInstance().likedPostIds.has(this.postId)
      this.isCollected = UserManager.getInstance().collectedPostIds.has(this.postId)
    }
  }
  onProfileChanged(): void { this.syncFollowState() }

  toggleLike(): void {
    this.isLiked = !this.isLiked; this.likes += this.isLiked ? 1 : -1
    let um = UserManager.getInstance()
    if (this.isLiked) { um.likedPostIds.add(this.postId); um.saveSets(); um.notifyPages() }
    else { um.likedPostIds.delete(this.postId); um.saveSets(); um.notifyPages() }
    if (this.isLiked && this.post.user) { um.addLike(this.post.user.id) }
    if (api.isConnected()) {
      let userId = UserManager.getInstance().getCurrentUser().id
      let authorId = this.post.user ? this.post.user.id : ''
      api.toggleLike(this.postId, userId, authorId)
    }
    this.likeScale = 1.8; animateTo({ duration: 200, curve: Curve.EaseOut }, () => { this.likeScale = 1 })
  }
  toggleCollect(): void {
    this.isCollected = !this.isCollected; this.collects += this.isCollected ? 1 : -1
    let um = UserManager.getInstance()
    if (this.isCollected) { um.collectedPostIds.add(this.postId); um.saveSets(); um.notifyPages() }
    else { um.collectedPostIds.delete(this.postId); um.saveSets(); um.notifyPages() }
    if (api.isConnected()) {
      let userId = um.getCurrentUser().id
      api.toggleCollect(this.postId, userId)
    }
    this.collectScale = 1.8; animateTo({ duration: 200, curve: Curve.EaseOut }, () => { this.collectScale = 1 })
  }
  copyPrompt(): void {
    pasteboard.getSystemPasteboard().setData(pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.post.promptText))
    promptAction.showToast({ message: '已复制Prompt到剪贴板', duration: 1500 })
  }

  sharePost(): void {
    let shareText = this.post.title + '\n\n' + this.post.promptText
    pasteboard.getSystemPasteboard().setData(pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, shareText))
    this.post.shares++
    let ex = MOCK_POSTS.findIndex((x: Post) => x.id === this.post.id)
    if (ex > -1) MOCK_POSTS[ex].shares = this.post.shares
    promptAction.showToast({ message: '已复制分享内容', duration: 1500 })
  }

  addComment(): void {
    if (!this.commentText.trim()) return
    let userId = UserManager.getInstance().getCurrentUser().id
    let authorId = this.post.user ? this.post.user.id : ''
    api.addComment(this.postId, userId, this.commentText.trim(), authorId, this.replyToCommentId)
    this.commentText = ''; this.showCommentInput = false
    this.replyToCommentId = ''; this.replyToUserName = ''
  }

  startReply(cmt: Comment): void {
    this.replyToCommentId = cmt.id
    this.replyToUserName = cmt.user.displayName
    this.showCommentInput = true
  }

  deleteComment(cmt: Comment): void {
    // Remove locally (Bridge handles server-side via post:delete pattern)
    let idx = this.comments.findIndex((c: Comment) => c.id === cmt.id)
    if (idx > -1) this.comments.splice(idx, 1)
    this.comments = [...this.comments]
    // Also remove from MOCK_COMMENTS cache
    let cached = MOCK_COMMENTS[this.postId]
    if (cached) {
      let ci = cached.findIndex((c: Comment) => c.id === cmt.id)
      if (ci > -1) cached.splice(ci, 1)
    }
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left')).width(24).height(24).fillColor(C_TEXT1)
          .onClick(() => { router.back() })
        Text('笔记详情').fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(24).height(24)
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      Scroll() {
        Column() {
          // Author
          Row() {
            Circle({ width: 40, height: 40 }).fill(avatarColor(this.post.user.displayName))
            Text(this.post.user.displayName[0]?.toUpperCase() || '?').fontSize(16).fontColor('#FFFFFF').fontWeight(FontWeight.Bold)
              .position({ x: 12, y: 10 })
            Column() {
              Text(this.post.user.displayName).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Medium)
              Text('Lv.' + this.post.user.level + ' · ' + this.post.createdAt).fontSize(F_CAPT).fontColor(C_TEXT3)
            }.margin({ left: S_MD }).alignItems(HorizontalAlign.Start)
            .onClick(() => { router.pushUrl({ url: 'pages/UserPage', params: { userId: this.post.user.id } }) })
            Blank()
            if (this.isMyPost() && !this.isEditing) {
              Button('编辑').fontSize(F_SM).fontColor(C_PRIMARY)
                .backgroundColor(C_BG).borderRadius(16).height(30).padding({ left: S_MD, right: S_MD })
                .borderWidth(1).borderColor(C_PRIMARY)
                .onClick(() => { this.startEdit() }).margin({ right: S_SM })
            }
            Button(this.isFollowingAuthor ? '已关注' : '+ 关注').fontSize(F_SM)
              .fontColor(this.isFollowingAuthor ? C_TEXT2 : '#FFFFFF')
              .backgroundColor(this.isFollowingAuthor ? C_BG : C_PRIMARY).borderRadius(16).height(30)
              .onClick(() => {
                this.isFollowingAuthor = !this.isFollowingAuthor
                let um = UserManager.getInstance()
                if (this.isFollowingAuthor) { um.followUser(this.post.user.id) }
                else { um.unfollowUser(this.post.user.id) }
                if (api.isConnected()) { api.toggleFollow(this.post.user.id, um.getCurrentUser().id) }
              })
          }.width('100%').padding(S_LG).backgroundColor(C_CARD)

          // Title
          if (this.isEditing) {
            TextInput({ text: this.editTitle }).fontSize(F_H2).fontColor(C_TEXT1).fontWeight(FontWeight.Bold)
              .width('100%').padding({ left: S_LG, right: S_LG, top: S_LG })
              .onChange((v: string) => { this.editTitle = v })
            TextArea({ text: this.editContent }).fontSize(F_BODY).fontColor(C_TEXT1)
              .width('100%').padding({ left: S_LG, right: S_LG, top: S_SM }).height(80)
              .onChange((v: string) => { this.editContent = v })
            TextArea({ text: this.editPrompt }).fontSize(F_SM).fontColor(C_TEXT1).fontFamily('monospace')
              .width('100%').padding({ left: S_LG, right: S_LG, top: S_SM }).height(120)
              .onChange((v: string) => { this.editPrompt = v })
            Row() {
              Button('保存').fontSize(F_BODY).fontColor('#FFFFFF').backgroundColor(C_PRIMARY).borderRadius(18).height(36)
                .onClick(() => { this.saveEdit() })
              Button('取消').fontSize(F_BODY).fontColor(C_TEXT2).backgroundColor(C_BG).borderRadius(18).height(36)
                .margin({ left: S_MD }).onClick(() => { this.cancelEdit() })
            }.padding({ left: S_LG, top: S_MD }).width('100%')
          } else {
            Text(this.post.title).fontSize(F_H2).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).width('100%')
              .padding({ left: S_LG, right: S_LG, top: S_LG }).lineHeight(28)
            // Desc
            if (this.post.content) {
              Text(this.post.content).fontSize(F_BODY).fontColor(C_TEXT2).width('100%')
                .padding({ left: S_LG, right: S_LG, top: S_SM }).lineHeight(22)
            }
          }

          // Category + model
          Row() {
            Text(this.post.category === 'prompt' ? '💬' : this.post.category === 'skill' ? '🛠' : this.post.category === 'vibe' ? '⚡' : '📖').fontSize(14)
            Text(' 适配: ' + this.post.targetModel).fontSize(F_CAPT).fontColor(C_BLUE)
              .padding({ left: S_SM, right: S_SM, top: 2, bottom: 2 }).backgroundColor('#E3F2FD').borderRadius(8)
          }.padding({ left: S_LG, right: S_LG, top: S_MD }).width('100%')

          // Tags
          if (this.post.tags.length > 0) {
            Row() {
              ForEach(this.post.tags, (t: string) => {
                Text('#' + t).fontSize(F_CAPT).fontColor(C_PRIMARY).margin({ right: S_SM })
                  .onClick(() => { router.pushUrl({ url: 'pages/SearchPage', params: { query: t } }) })
              })
            }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM })
          }

          // Prompt block
          Column() {
            Row() {
              Text('📋 Prompt原文').fontSize(F_SM).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1)
              Button('📋 复制').fontSize(F_SM).fontColor(C_BLUE).backgroundColor(Color.Transparent)
                .onClick(() => { this.copyPrompt() })
              Button('🎨 改编').fontSize(F_SM).fontColor(C_PRIMARY).backgroundColor(Color.Transparent)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/CreatePage', params: {
                    remixPrompt: this.post.promptText,
                    remixTitle: '改编自 ' + this.post.title,
                    remixAuthor: this.post.user.displayName
                  }})
                })
            }.width('100%').padding({ left: S_MD, right: S_MD, top: S_MD })
            Text(this.post.promptText).fontSize(F_SM).fontColor(C_TEXT1).fontFamily('monospace')
              .padding(S_MD).width('100%').textAlign(TextAlign.Start).lineHeight(20)
          }
          .width('100%').backgroundColor('#F8F9FA').borderRadius(R_LG).borderWidth(1).borderColor(C_BORDER)
          .margin({ left: S_LG, right: S_LG, top: S_LG })

          // Action bar
          Row() {
            Row() {
              Text(this.isLiked ? '❤️' : '🤍').fontSize(22).scale({ x: this.likeScale, y: this.likeScale })
              Text(this.likes.toString()).fontSize(F_SM).fontColor(C_TEXT2).margin({ left: S_XS })
            }.onClick(() => { this.toggleLike() })

            Row() {
              Text(this.isCollected ? '⭐' : '☆').fontSize(22).scale({ x: this.collectScale, y: this.collectScale })
              Text(this.collects.toString()).fontSize(F_SM).fontColor(C_TEXT2).margin({ left: S_XS })
            }.margin({ left: 24 }).onClick(() => { this.toggleCollect() })

            Row() {
              Text('💬').fontSize(22)
              Text(this.comments.length.toString()).fontSize(F_SM).fontColor(C_TEXT2).margin({ left: S_XS })
            }.margin({ left: 24 }).onClick(() => { this.showCommentInput = true })

            Row() {
              Text('↗').fontSize(20).fontColor(C_TEXT2)
              Text(this.post.shares.toString()).fontSize(F_SM).fontColor(C_TEXT2).margin({ left: S_XS })
            }.margin({ left: 24 }).onClick(() => { this.sharePost() })

            Blank()
          }.width('100%').padding({ left: S_LG, right: S_LG, top: S_LG })

          Divider().color(C_BORDER).margin({ left: S_LG, right: S_LG, top: S_LG })

          // Comments
          Text('评论 (' + this.comments.length + ')').fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Bold)
            .width('100%').padding({ left: S_LG, top: S_LG })

          ForEach(this.comments, (cmt: Comment) => {
            Column() {
              Row() {
                Circle({ width: 32, height: 32 }).fill(avatarColor(cmt.user.displayName))
                Text(cmt.user.displayName[0]?.toUpperCase() || '?').fontSize(12).fontColor('#FFFFFF').fontWeight(FontWeight.Bold)
                  .position({ x: 10, y: 8 })
                Column() {
                  Row() {
                    Text(cmt.user.displayName).fontSize(F_SM).fontColor(C_TEXT1).fontWeight(FontWeight.Medium)
                    Text(' · ' + cmt.createdAt).fontSize(F_CAPT).fontColor(C_TEXT3).margin({ left: S_XS })
                  }
                  Text(cmt.content).fontSize(F_BODY).fontColor(C_TEXT1).margin({ top: 2 }).width('100%')
                  Row() {
                    Text(cmt.liked ? '❤️' : '🤍').fontSize(14)
                      .onClick(() => {
                        cmt.liked = !cmt.liked
                        cmt.likes += cmt.liked ? 1 : -1
                        this.comments = [...this.comments]
                      })
                    Text(cmt.likes.toString()).fontSize(F_CAPT).fontColor(C_TEXT3).margin({ left: S_XS, right: S_LG })
                    Text('回复').fontSize(F_CAPT).fontColor(C_PRIMARY)
                      .onClick(() => { this.startReply(cmt) })
                    if (cmt.user.id === this.myUserId) {
                      Text(' · 删除').fontSize(F_CAPT).fontColor(C_RED).margin({ left: S_LG })
                        .onClick(() => { this.deleteComment(cmt) })
                    }
                  }.margin({ top: S_XS })
                }.layoutWeight(1).margin({ left: S_SM }).alignItems(HorizontalAlign.Start)
              }.width('100%')

              // Replies
              if (cmt.replies.length > 0) {
                ForEach(cmt.replies, (r: Comment) => {
                  Row() {
                    Text('↳').fontSize(F_SM).fontColor(C_TEXT3).margin({ right: S_XS })
                    Circle({ width: 24, height: 24 }).fill(avatarColor(r.user.displayName)).margin({ right: S_SM })
                    Text(r.user.displayName[0]?.toUpperCase() || '?').fontSize(10).fontColor('#FFFFFF').fontWeight(FontWeight.Bold)
                      .position({ x: 7, y: 5 })
                    Column() {
                      Text(r.user.displayName).fontSize(F_SM).fontColor(C_TEXT1).fontWeight(FontWeight.Medium)
                      Text(r.content).fontSize(F_BODY).fontColor(C_TEXT1)
                    }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                  }.width('100%').padding({ left: 40, top: S_SM })
                }, (r: Comment) => r.id)
              }
            }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD })
          }, (cmt: Comment) => cmt.id)

          // Related posts
          if (this.getRelatedPosts().length > 0) {
            Divider().color(C_BORDER).margin({ left: S_LG, right: S_LG, top: S_LG })
            Text('相似推荐').fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Bold)
              .width('100%').padding({ left: S_LG, top: S_LG })
            ForEach(this.getRelatedPosts(), (rp: Post) => {
              Row() {
                Text(rp.category === 'prompt' ? '💬' : rp.category === 'skill' ? '🛠' : '⚡').fontSize(16)
                Column() {
                  Text(rp.title).fontSize(F_SM).fontColor(C_TEXT1).fontWeight(FontWeight.Medium).maxLines(1)
                  Text(rp.user.displayName + ' · ' + rp.likes + '赞').fontSize(F_CAPT).fontColor(C_TEXT3)
                }.layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: S_SM })
                Image($r('sys.symbol.chevron_right')).width(14).height(14).fillColor(C_TEXT3)
              }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_SM })
              .onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: rp.id } }) })
            }, (rp: Post) => rp.id)
          }

          Column().height(40) // spacer for bottom input
        }.width('100%')
      }.layoutWeight(1).width('100%')

      // Bottom comment input
      if (this.showCommentInput) {
        Column() {
          if (this.replyToUserName) {
            Row() {
              Text('回复 @' + this.replyToUserName).fontSize(F_CAPT).fontColor(C_PRIMARY)
              Text(' ✕').fontSize(F_CAPT).fontColor(C_TEXT3)
                .onClick(() => { this.replyToCommentId = ''; this.replyToUserName = '' })
            }.padding({ left: S_LG, top: S_XS, bottom: S_XS }).width('100%')
          }
          Row() {
          TextInput({ placeholder: this.replyToUserName ? '回复 @' + this.replyToUserName + '...' : '写下你的评论...', text: this.commentText })
            .fontColor(C_TEXT1).fontSize(F_BODY).backgroundColor(C_CARD).borderRadius(20)
            .borderWidth(1).borderColor(C_BORDER).layoutWeight(1).height(40).padding({ left: S_LG })
            .onChange((v: string) => { this.commentText = v }).onSubmit(() => { this.addComment() })
          Text('发送').fontSize(F_BODY).fontColor(this.commentText.trim() ? C_PRIMARY : C_TEXT3)
            .margin({ left: S_MD }).fontWeight(FontWeight.Bold).onClick(() => { this.addComment() })
        }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM, bottom: S_SM }).backgroundColor(C_CARD).borderWidth({ top: 0.5 }).borderColor(C_BORDER)
        }.width('100%')
      }
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
