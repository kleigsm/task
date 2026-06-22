import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_RED, C_BORDER,
  S_XS, S_SM, S_MD, S_LG, S_XL, R_LG, F_CAPT, F_SM, F_BODY, F_H3 } from '../common/Constants'
import { VNotification } from '../common/Models'
import { MOCK_NOTIFICATIONS } from '../common/MockData'
import { api } from '../common/ApiClient'
import { UserManager } from '../common/UserManager'
import router from '@ohos.router'

@Component export struct NotificationsPage {
  @State notifications: VNotification[] = MOCK_NOTIFICATIONS

  aboutToAppear(): void {
    api.onMessage((type: string, data: Record<string, Object>) => {
      if (type === 'user:notifications' && data['notifications']) {
        let list = data['notifications'] as VNotification[]
        if (list.length > 0) this.notifications = list
      }
    })
    if (api.isConnected()) {
      api.fetchNotifications(UserManager.getInstance().getCurrentUser().id)
    }
  }

  getUnread(): number { return this.notifications.filter(n => !n.read).length }

  markAllRead(): void {
    this.notifications.forEach(n => { n.read = true })
    this.notifications = [...this.notifications]
  }

  getIcon(type: string): string {
    switch (type) { case 'like': return '❤️'; case 'collect': return '⭐'; case 'comment': return '💬'; case 'follow': return '👋'; case 'reply': return '↩️'; default: return '🔔' }
  }

  build() {
    Column() {
      Row() {
        Text('动态').fontSize(F_H3).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1)
        if (this.getUnread() > 0) {
          Text('全部已读').fontSize(F_SM).fontColor(C_PRIMARY).onClick(() => { this.markAllRead() })
        }
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      List() {
        ForEach(this.notifications, (n: VNotification) => {
          ListItem() {
            Row() {
              Stack() {
                Text(this.getIcon(n.type)).fontSize(24)
                if (!n.read) { Circle({ width: 8, height: 8 }).fill(C_RED).position({ x: 20, y: 0 }) }
              }.margin({ right: S_MD })

              Column() {
                Row() {
                  Text(n.fromUser.displayName).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Medium)
                  Text(' ' + n.content).fontSize(F_BODY).fontColor(C_TEXT2)
                }
                Text(n.createdAt).fontSize(F_CAPT).fontColor(C_TEXT3).margin({ top: 2 })
              }.layoutWeight(1).alignItems(HorizontalAlign.Start)
            }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
            .backgroundColor(n.read ? C_BG : C_CARD)
            .onClick(() => {
              n.read = true; this.notifications = [...this.notifications]
              if (n.postId) router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: n.postId } })
            })
          }
        }, (n: VNotification) => n.id)
      }.layoutWeight(1).width('100%')
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
