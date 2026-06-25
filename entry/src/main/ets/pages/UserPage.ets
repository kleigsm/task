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
  @StorageLink('profileVersion') _pv: number = 0
  @State showFollowList: boolean = false
  @State showFollowerList: boolean = false
  private um: UserManager = UserManager.getInstance()
  private userPosts: Post[] = []
  private myId: string = ''

  aboutToAppear(): void {
    this.myId = UserManager.getInstance().getCurrentUser().id
    let params = router.getParams() as Record<string, Object>
    let uid: string = params && params['userId'] ? params['userId'] as string : 'u1'
    let u = MOCK_USERS.find((x: User) => x.id === uid)
    if (u) { this.currentUser = u }
    this.userPosts = MOCK_POSTS.filter((p: Post) => p.user.id === uid)

    api.onMessage((type: string, data: Record<string, Object>) => {
      if (type === 'user:follow_result' && data['followers'] !== undefined) {
        this.currentUser.followers = data['followers'] as number
      }
      if (type === 'msg:sent') { promptAction.showToast({ message: '消息已发送', duration: 1500 }) }
    })
  }

  toggleFollow(): void {
    let um = UserManager.getInstance()
    let f = um.isUserFollowed(this.currentUser.id)
    if (f) { um.unfollowUser(this.currentUser.id) }
    else { um.followUser(this.currentUser.id) }
    if (api.isConnected()) { api.toggleFollow(this.currentUser.id, this.myId) }
  }

  sendMsg(): void {
    if (api.isConnected()) {
      router.pushUrl({ url: 'pages/MessagesPage', params: { chatWith: this.currentUser.id, chatName: this.currentUser.displayName } })
    } else {
      promptAction.showToast({ message: '离线模式不支持私信', duration: 1500 })
    }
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
            .onClick(() => { this.showFollowerList = !this.showFollowerList; this.showFollowList = false })
          Column() { Text(this.currentUser.following.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('关注').fontSize(F_CAPT).fontColor(C_TEXT3) }.margin({ left: S_2XL })
            .onClick(() => { this.showFollowList = !this.showFollowList; this.showFollowerList = false })
        }.width('100%').margin({ top: S_MD })
        Row() {
          Button(UserManager.getInstance().isUserFollowed(this.currentUser.id) ? '已关注' : '+ 关注').fontSize(F_BODY)
            .fontColor(UserManager.getInstance().isUserFollowed(this.currentUser.id) ? C_TEXT2 : '#FFFFFF')
            .backgroundColor(UserManager.getInstance().isUserFollowed(this.currentUser.id) ? C_BG : C_PRIMARY).borderRadius(20).height(36).layoutWeight(1)
            .onClick(() => { this.toggleFollow() })
          Button('私信').fontSize(F_BODY).fontColor(C_PRIMARY).backgroundColor(C_CARD)
            .borderRadius(20).height(36).layoutWeight(1).margin({ left: S_MD })
            .borderWidth(1).borderColor(C_PRIMARY)
            .onClick(() => { this.sendMsg() })
        }.width('100%').margin({ top: S_MD })
      }.width('100%').padding(S_LG).backgroundColor(C_CARD)

      if (this.showFollowList && this.currentUser.following > 0) {
        Column() {
          Text('关注的人').fontSize(F_CAPT).fontColor(C_TEXT3).margin({ bottom: S_SM }).width('100%')
          ForEach(MOCK_USERS.filter((u2: User) => this.um.isUserFollowed(u2.id)), (u2: User) => {
            Row() {
              Text(u2.avatar || '👤').fontSize(22).margin({ right: S_SM })
              Text(u2.displayName).fontSize(F_BODY).fontColor(C_TEXT1).layoutWeight(1)
              Image($r('sys.symbol.chevron_right')).width(14).height(14).fillColor(C_TEXT3)
            }.width('100%').padding({ top: S_SM, bottom: S_SM })
          }, (u2: User) => u2.id)
        }.width('100%').padding(S_LG).backgroundColor(C_CARD).margin({ top: S_SM })
      }
      if (this.showFollowerList && this.currentUser.followers > 0) {
        Column() {
          Text('粉丝').fontSize(F_CAPT).fontColor(C_TEXT3).margin({ bottom: S_SM }).width('100%')
          ForEach(MOCK_USERS.filter((u2: User) => this.um.getFollowerIds(this.currentUser.id).has(u2.id)), (u2: User) => {
            Row() { Text(u2.avatar || '👤').fontSize(22).margin({ right: S_SM }); Text(u2.displayName).fontSize(F_BODY).fontColor(C_TEXT1).layoutWeight(1); Image($r('sys.symbol.chevron_right')).width(14).height(14).fillColor(C_TEXT3) }.width('100%').padding({ top: S_SM, bottom: S_SM })
          }, (u2: User) => u2.id)
        }.width('100%').padding(S_LG).backgroundColor(C_CARD).margin({ top: S_SM })
      }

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
