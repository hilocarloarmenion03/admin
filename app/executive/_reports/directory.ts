export const directory = {
  reading:{dataset:"manga_title_engagement_monthly",department:"Manga & Light Novel",title:"Reading",heading:"Manga reading",member:"Work",href:"/executive/reading"},
  books:{dataset:"manga_book_sales_monthly",department:"Manga & Light Novel",title:"Book sales",heading:"Book sales",member:"Volume",href:"/executive/book-sales"},
  viewing:{dataset:"anime_title_viewing_monthly",department:"Anime",title:"Viewing",heading:"Anime viewing",member:"Title",href:"/executive/viewing"},
  subscriptions:{dataset:"anime_subscriptions_monthly",department:"Anime",title:"Subscriptions",heading:"Anime subscriptions",member:"Offer",href:"/executive/subscriptions"},
  sales:{dataset:"merch_sales_monthly",department:"Merchandise",title:"Merchandise sales",heading:"Merchandise sales",member:"SKU",href:"/executive/merch-sales"},
  inventory:{dataset:"merch_inventory_daily",department:"Merchandise",title:"Inventory",heading:"Merchandise inventory",member:"SKU",href:"/executive/inventory"}
} as const;
