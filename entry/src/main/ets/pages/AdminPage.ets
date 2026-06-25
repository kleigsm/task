import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_RED,
  S_SM, S_MD, S_LG, S_XL, R_LG, F_CAPT, F_SM, F_BODY, F_LG } from '../common/Constants'
import { Post, User } from '../common/Models'
import { MOCK_POSTS, MOCK_USERS } from '../common/MockData'
import { UserManager } from '../common/UserManager'
import router from '@ohos.router'

@Entry @Component struct AdminPage {
  @State postCount: number = MOCK_POSTS.length
  @State userCount: number = MOCK_USERS.length
  @State allPosts: Post[] = [...MOCK_POSTS]

  aboutToAppear(): void {
    if (!UserManager.getInstance().isAdmin) {
      router.back()
    }
  }

  deletePost(postId: string): void {
    let idx = MOCK_POSTS.findIndex((p: Post) => p.id === postId)
    if (idx > -1) { MOCK_POSTS.splice(idx, 1) }
    this.postCount = MOCK_POSTS.length
    this.allPosts = [...MOCK_POSTS]
  }

  deleteUser(userId: string): void {
    let idx = MOCK_USERS.findIndex((u: User) => u.id === userId)
    if (idx > -1) { MOCK_USERS.splice(idx, 1) }
    this.userCount = MOCK_USERS.length
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left')).width(24).height(24).fillColor(C_TEXT1)
          .onClick(() => { router.back() })
        Text('🔰 管理后台').fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(24)
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      Scroll() {
        Column() {
          // Stats cards
          Row() {
            Column() {
              Text(this.postCount.toString()).fontSize(28).fontColor(C_PRIMARY).fontWeight(FontWeight.Bold)
              Text('总帖子').fontSize(F_CAPT).fontColor(C_TEXT3)
            }
            .width('48%').padding(S_LG).backgroundColor(C_CARD).borderRadius(R_LG)

            Column() {
              Text(this.userCount.toString()).fontSize(28).fontColor(C_PRIMARY).fontWeight(FontWeight.Bold)
              Text('总用户').fontSize(F_CAPT).fontColor(C_TEXT3)
            }
            .width('48%').padding(S_LG).backgroundColor(C_CARD).borderRadius(R_LG).margin({ left: '4%' })
          }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD })

          // Post list
          Text('帖子管理').fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Bold)
            .width('100%').padding({ left: S_LG, top: S_LG })

          ForEach(this.allPosts, (p: Post) => {
            Row() {
              Column() {
                Text(p.title).fontSize(F_SM).fontColor(C_TEXT1).fontWeight(FontWeight.Medium).maxLines(1)
                Text(p.user.displayName + ' · ' + p.likes + '赞 · ' + p.createdAt)
                  .fontSize(F_CAPT).fontColor(C_TEXT3)
              }.layoutWeight(1).alignItems(HorizontalAlign.Start)
              Button('删除').fontSize(11).fontColor('#FFFFFF').backgroundColor(C_RED)
                .borderRadius(12).height(28).padding({ left: S_MD, right: S_MD })
                .onClick(() => { this.deletePost(p.id) })
            }.width('100%').padding(S_LG)
          }, (p: Post) => p.id)

          Column().height(40)
        }.width('100%')
      }.layoutWeight(1).width('100%')
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
