import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_RED, C_COLLECT, C_BLUE, C_BORDER, C_GLASS,
  S_XS, S_SM, S_MD, S_LG, S_XL, R_MD, R_LG, F_CAPT, F_SM, F_BODY, F_LG, F_H2, TARGET_MODELS } from '../common/Constants'
import { Post, Comment, User } from '../common/Models'
import { MOCK_POSTS, MOCK_COMMENTS } from '../common/MockData'
import { UserManager } from '../common/UserManager'
import router from '@ohos.router'
import { pasteboard } from '@kit.BasicServicesKit'
import { promptAction } from '@kit.ArkUI'

@Entry @Component struct PostDetailPage {
  @State post: Post = new Post()
  @State comments: Comment[] = []
  @State commentText: string = ''
  @State showCommentInput: boolean = false
  @State isLiked: boolean = false
  @State isCollected: boolean = false
  @State likes: number = 0
  @State collects: number = 0
  private postId: string = ''

  aboutToAppear(): void {
    let params = router.getParams() as Record<string, Object>
    if (params && params['postId']) {
      this.postId = params['postId'] as string
      let p = MOCK_POSTS.find(x => x.id === this.postId)
      if (p) {
        this.post = p; this.isLiked = p.isLiked; this.isCollected = p.isCollected
        this.likes = p.likes; this.collects = p.collects
      }
      let c = MOCK_COMMENTS[this.postId]
      if (c) this.comments = [...c]
    }
  }

  @State likeScale: number = 1
  @State collectScale: number = 1

  toggleLike(): void {
    this.isLiked = !this.isLiked; this.likes += this.isLiked ? 1 : -1
    this.likeScale = 1.4; animateTo({ duration: 150, curve: Curve.EaseOut }, () => { this.likeScale = 1 })
  }
  toggleCollect(): void {
    this.isCollected = !this.isCollected; this.collects += this.isCollected ? 1 : -1
    this.collectScale = 1.4; animateTo({ duration: 150, curve: Curve.EaseOut }, () => { this.collectScale = 1 })
    if (this.isCollected) promptAction.showToast({ message: '已收藏', duration: 1500 })
  }
  copyPrompt(): void {
    pasteboard.getSystemPasteboard().setData(pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.post.promptText))
    promptAction.showToast({ message: '已复制Prompt到剪贴板', duration: 1500 })
  }
  addComment(): void {
    if (!this.commentText.trim()) return
    let c = new Comment()
    c.id = 'c' + Date.now(); c.postId = this.postId; c.user = UserManager.getInstance().getCurrentUser(); c.content = this.commentText
    c.likes = 0; c.createdAt = '刚刚'; c.replyTo = ''
    this.comments = [c, ...this.comments]; this.commentText = ''; this.showCommentInput = false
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
            Circle({ width: 40, height: 40 }).fill('#E3F2FD')
            Column() {
              Text(this.post.user.displayName).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Medium)
              Text('Lv.' + this.post.user.level + ' · ' + this.post.createdAt).fontSize(F_CAPT).fontColor(C_TEXT3)
            }.margin({ left: S_MD }).alignItems(HorizontalAlign.Start)
            Blank()
            Button('+ 关注').fontSize(F_SM).fontColor('#FFFFFF').backgroundColor(C_PRIMARY).borderRadius(16).height(30)
          }.width('100%').padding(S_LG).backgroundColor(C_CARD)

          // Title
          Text(this.post.title).fontSize(F_H2).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).width('100%')
            .padding({ left: S_LG, right: S_LG, top: S_LG }).lineHeight(28)

          // Desc
          if (this.post.content) {
            Text(this.post.content).fontSize(F_BODY).fontColor(C_TEXT2).width('100%')
              .padding({ left: S_LG, right: S_LG, top: S_SM }).lineHeight(22)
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
              })
            }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM })
          }

          // Prompt block
          Column() {
            Row() {
              Text('📋 Prompt原文').fontSize(F_SM).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1)
              Button('📋 复制').fontSize(F_SM).fontColor(C_BLUE).backgroundColor(Color.Transparent)
                .onClick(() => { this.copyPrompt() })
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

            Blank()
          }.width('100%').padding({ left: S_LG, right: S_LG, top: S_LG })

          Divider().color(C_BORDER).margin({ left: S_LG, right: S_LG, top: S_LG })

          // Comments
          Text('评论 (' + this.comments.length + ')').fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Bold)
            .width('100%').padding({ left: S_LG, top: S_LG })

          ForEach(this.comments, (cmt: Comment) => {
            Column() {
              Row() {
                Circle({ width: 32, height: 32 }).fill('#E3F2FD')
                Column() {
                  Row() {
                    Text(cmt.user.displayName).fontSize(F_SM).fontColor(C_TEXT1).fontWeight(FontWeight.Medium)
                    Text(' · ' + cmt.createdAt).fontSize(F_CAPT).fontColor(C_TEXT3).margin({ left: S_XS })
                  }
                  Text(cmt.content).fontSize(F_BODY).fontColor(C_TEXT1).margin({ top: 2 }).width('100%')
                  Row() {
                    Text('❤ ' + cmt.likes).fontSize(F_CAPT).fontColor(C_TEXT3).margin({ right: S_LG })
                    Text('回复').fontSize(F_CAPT).fontColor(C_TEXT3)
                  }.margin({ top: S_XS })
                }.layoutWeight(1).margin({ left: S_SM }).alignItems(HorizontalAlign.Start)
              }.width('100%')

              // Replies
              if (cmt.replies.length > 0) {
                ForEach(cmt.replies, (r: Comment) => {
                  Row() {
                    Text('↳').fontSize(F_SM).fontColor(C_TEXT3).margin({ right: S_XS })
                    Circle({ width: 24, height: 24 }).fill('#E3F2FD').margin({ right: S_SM })
                    Column() {
                      Text(r.user.displayName).fontSize(F_SM).fontColor(C_TEXT1).fontWeight(FontWeight.Medium)
                      Text(r.content).fontSize(F_BODY).fontColor(C_TEXT1)
                    }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                  }.width('100%').padding({ left: 40, top: S_SM })
                }, (r: Comment) => r.id)
              }
            }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD })
          }, (cmt: Comment) => cmt.id)

          Column().height(40) // spacer for bottom input
        }.width('100%')
      }.layoutWeight(1).width('100%')

      // Bottom comment input
      if (this.showCommentInput) {
        Row() {
          TextInput({ placeholder: '写下你的评论...', text: this.commentText })
            .fontColor(C_TEXT1).fontSize(F_BODY).backgroundColor(C_CARD).borderRadius(20)
            .borderWidth(1).borderColor(C_BORDER).layoutWeight(1).height(40).padding({ left: S_LG })
            .onChange((v: string) => { this.commentText = v }).onSubmit(() => { this.addComment() })
          Text('发送').fontSize(F_BODY).fontColor(this.commentText.trim() ? C_PRIMARY : C_TEXT3)
            .margin({ left: S_MD }).fontWeight(FontWeight.Bold).onClick(() => { this.addComment() })
        }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM, bottom: S_SM }).backgroundColor(C_CARD).borderWidth({ top: 0.5 }).borderColor(C_BORDER)
      }
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
