import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY,
  S_SM, S_MD, S_LG, S_2XL, F_CAPT, F_SM, F_BODY, F_LG } from '../common/Constants'
import { Post, User } from '../common/Models'
import { MOCK_POSTS, MOCK_USERS } from '../common/MockData'
import { UserManager } from '../common/UserManager'
import { api } from '../common/ApiClient'
import router from '@ohos.router'
import { promptAction } from '@kit.ArkUI'

@Entry @Component struct UserPage {
  @State currentUser: User = MOCK_USERS[0]
  @State isFollowing: boolean = false
  private userPosts: Post[] = []
  private myId: string = ''

  aboutToAppear(): void {
    this.myId = UserManager.getInstance().getCurrentUser().id
    let params = router.getParams() as Record<string, Object>
    let uid: string = params && params['userId'] ? params['userId'] as string : 'u1'
    let um = UserManager.getInstance()
    this.isFollowing = um.isUserFollowed(uid)
    let u = MOCK_USERS.find((x: User) => x.id === uid)
    if (u) { this.currentUser = u }
    this.userPosts = MOCK_POSTS.filter((p: Post) => p.user.id === uid)

    api.onMessage((type: string, data: Record<string, Object>) => {
      if (type === 'user:follow_result' && data['isFollowing'] !== undefined) {
        this.isFollowing = data['isFollowing'] as boolean
        this.currentUser.followers = data['followers'] as number
      }
      if (type === 'msg:sent') { promptAction.showToast({ message: '消息已发送', duration: 1500 }) }
    })
  }

  toggleFollow(): void {
    this.isFollowing = !this.isFollowing
    if (this.isFollowing) { UserManager.getInstance().followUser(this.currentUser.id) }
    else { UserManager.getInstance().unfollowUser(this.currentUser.id) }
    if (api.isConnected()) { api.toggleFollow(this.currentUser.id, this.myId) }
    this.currentUser.followers += this.isFollowing ? 1 : -1
  }

  sendMsg(): void {
    let content: string = 'Hi ' + this.currentUser.displayName + '！对你的作品很感兴趣，想交流一下～'
    if (api.isConnected()) { api.sendMessage(this.myId, this.currentUser.id, content) }
    else { promptAction.showToast({ message: '离线模式不支持私信', duration: 1500 }) }
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left')).width(24).height(24).fillColor(C_TEXT1).onClick(() => { router.back() })
        Text(this.currentUser.displayName).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(24)
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      Column() {
        if (this.currentUser.avatar) { Text(this.currentUser.avatar).fontSize(56) } else { Circle({ width: 72, height: 72 }).fill('#E3F2FD') }
        Text(this.currentUser.displayName).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).margin({ top: S_MD })
        Text('@' + this.currentUser.username + ' · Lv.' + this.currentUser.level).fontSize(F_SM).fontColor(C_TEXT3)
        Text(this.currentUser.bio).fontSize(F_BODY).fontColor(C_TEXT2).margin({ top: S_SM }).textAlign(TextAlign.Center).width('80%')
        Row() {
          Column() { Text(this.currentUser.followers.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('粉丝').fontSize(F_CAPT).fontColor(C_TEXT3) }
          Column() { Text(this.currentUser.following.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('关注').fontSize(F_CAPT).fontColor(C_TEXT3) }.margin({ left: S_2XL })
        }.width('100%').margin({ top: S_MD })
        Row() {
          Button(this.isFollowing ? '已关注' : '+ 关注').fontSize(F_BODY)
            .fontColor(this.isFollowing ? C_TEXT2 : '#FFFFFF')
            .backgroundColor(this.isFollowing ? C_BG : C_PRIMARY).borderRadius(20).height(36).layoutWeight(1)
            .onClick(() => { this.toggleFollow() })
          Button('私信').fontSize(F_BODY).fontColor(C_PRIMARY).backgroundColor(C_CARD)
            .borderRadius(20).height(36).layoutWeight(1).margin({ left: S_MD })
            .borderWidth(1).borderColor(C_PRIMARY)
            .onClick(() => { this.sendMsg() })
        }.width('100%').margin({ top: S_MD })
      }.width('100%').padding(S_LG).backgroundColor(C_CARD)

      List() {
        ForEach(this.userPosts, (p: Post) => {
          ListItem() {
            Row() {
              Text(p.title).fontSize(F_BODY).fontColor(C_TEXT1).maxLines(1).layoutWeight(1)
              Text(p.likes.toString()).fontSize(F_CAPT).fontColor(C_TEXT3)
            }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
            .onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: p.id } }) })
          }
        }, (p: Post) => p.id)
      }.layoutWeight(1).width('100%')
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
