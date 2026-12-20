package com.seecen.backend_server.ai;

import org.springframework.ai.tool.annotation.Tool;
import org.springframework.ai.tool.annotation.ToolParam;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * 校园美食业务工具：同时供千问对话（Function Calling）和 MCP Server 暴露使用
 */
@Component
public class FoodTools {

    private record DishItem(
            String id,
            String name,
            double price,
            String storeId,
            String storeName,
            String categories,
            String description,
            String sales,
            boolean hot
    ) {
    }

    private static final List<DishItem> DISHES = List.of(
            new DishItem("beef_noodle", "红烧牛肉面", 16.8, "first", "第一食堂 · 三楼档口",
                    "热销,面食", "汤浓肉厚，手工拉面现煮，月售 312，好评 98%", "月售 312", true),
            new DishItem("chicken_burger", "香辣鸡腿堡", 13.5, "first", "第一食堂 · 三楼档口",
                    "热销,快餐", "现炸鸡腿肉，配秘制酱料，月售 268，好评 96%", "月售 268", true),
            new DishItem("braised_chicken_rice", "黄焖鸡米饭", 18.0, "first", "第一食堂 · 三楼档口",
                    "热销,主食,快餐", "砂锅现焖，赠送例汤，月售 421，好评 99%", "月售 421", true),
            new DishItem("sesame_noodles", "藤椒鸡丝凉面", 12.0, "first", "第一食堂 · 三楼档口",
                    "热销,面食,轻食", "清爽微麻，夏日必点，月售 186，好评 95%", "月售 186", true),
            new DishItem("watermelon_juice", "鲜榨西瓜汁", 8.9, "first", "第一食堂 · 三楼档口",
                    "热销,饮品", "当日鲜榨，500ml 大杯，月售 152，好评 97%", "月售 152", true),
            new DishItem("tiramisu", "提拉米苏杯", 15.0, "first", "第一食堂 · 三楼档口",
                    "甜点", "宿舍甜品站直送，月售 98，好评 99%", "月售 98", false),
            new DishItem("tomato_egg_noodle", "番茄鸡蛋面", 11.0, "first", "第一食堂 · 三楼档口",
                    "面食", "家常番茄鸡蛋卤，酸甜开胃，月售 205，好评 96%", "月售 205", false),
            new DishItem("oil_pulled_noodles", "油泼扯面", 14.0, "first", "第一食堂 · 三楼档口",
                    "面食", "宽面现扯，油泼辣子香，月售 143，好评 95%", "月售 143", false),
            new DishItem("sour_beef_noodle", "酸汤肥牛面", 19.0, "first", "第一食堂 · 三楼档口",
                    "面食", "酸辣金汤，肥牛嫩滑，月售 97，好评 97%", "月售 97", false),
            new DishItem("lemon_water", "冰鲜柠檬水", 4.0, "mixue", "蜜雪冰城 · 榆中店",
                    "饮品", "中杯鲜柠檬，清爽解腻，月售 520，好评 98%", "月售 520", false)
    );

    @Tool(name = "search_dishes", description = "按关键词和/或分类查询校园外卖平台在售菜品，返回名称、价格、店铺、分类和简介")
    public String searchDishes(
            @ToolParam(description = "菜品关键词，例如 牛肉、面、鸡、柠檬水、甜点；不传表示不过滤", required = false) String keyword,
            @ToolParam(description = "分类名称，可选：热销、主食、面食、快餐、轻食、饮品、甜点；不传表示不过滤", required = false) String category) {

        String kw = keyword == null ? "" : keyword.trim().toLowerCase(Locale.ROOT);
        String cat = category == null ? "" : category.trim();

        List<DishItem> result = new ArrayList<>();
        for (DishItem dish : DISHES) {
            boolean matchKeyword = kw.isEmpty()
                    || dish.name().toLowerCase(Locale.ROOT).contains(kw)
                    || dish.description().toLowerCase(Locale.ROOT).contains(kw)
                    || dish.categories().contains(kw);
            boolean matchCategory = cat.isEmpty() || dish.categories().contains(cat);
            if (matchKeyword && matchCategory) {
                result.add(dish);
            }
        }

        if (result.isEmpty()) {
            return "没有找到符合条件的菜品。在售菜品有：" + DISHES.stream().map(DishItem::name).reduce((a, b) -> a + "、" + b).orElse("");
        }
        return formatDishes(result);
    }

    @Tool(name = "recommend_dishes", description = "根据预算和/或分类推荐菜品，适合用户问“20元以内吃什么”“想喝饮品”等场景")
    public String recommendDishes(
            @ToolParam(description = "最高预算（元），不传表示不限预算", required = false) Double maxPrice,
            @ToolParam(description = "分类名称，可选：热销、主食、面食、快餐、轻食、饮品、甜点；不传表示不限分类", required = false) String category) {

        String cat = category == null ? "" : category.trim();
        List<DishItem> result = new ArrayList<>();
        for (DishItem dish : DISHES) {
            boolean matchPrice = maxPrice == null || dish.price() <= maxPrice;
            boolean matchCategory = cat.isEmpty() || dish.categories().contains(cat);
            if (matchPrice && matchCategory) {
                result.add(dish);
            }
        }
        result.sort((a, b) -> {
            if (a.hot() != b.hot()) {
                return a.hot() ? -1 : 1;
            }
            return Double.compare(a.price(), b.price());
        });
        if (result.isEmpty()) {
            return "当前预算和分类条件下没有合适菜品，可以适当提高预算或更换分类。";
        }
        if (result.size() > 5) {
            result = new ArrayList<>(result.subList(0, 5));
        }
        return "为你推荐以下菜品：\n" + formatDishes(result);
    }

    @Tool(name = "get_store_info", description = "查询校园外卖店铺信息，包括门店位置、配送费、预计送达时间和在售菜品")
    public String getStoreInfo(
            @ToolParam(description = "店铺名称关键词，例如 第一食堂、蜜雪冰城；不传表示查询全部店铺", required = false) String storeName) {

        String name = storeName == null ? "" : storeName.trim().toLowerCase(Locale.ROOT);
        boolean queryFirst = name.isEmpty() || name.contains("第一") || name.contains("食堂") || name.contains("first");
        boolean queryMixue = name.isEmpty() || name.contains("蜜雪") || name.contains("mixue");

        StringBuilder sb = new StringBuilder();
        if (queryFirst) {
            sb.append("第一食堂 · 三楼档口（自营）：配送费 2 元，预计 25 分钟送达。");
            sb.append("在售菜品：").append(DISHES.stream()
                    .filter(d -> "first".equals(d.storeId()))
                    .map(d -> d.name() + "（" + d.price() + " 元）")
                    .reduce((a, b) -> a + "、" + b).orElse("暂无")).append("。\n");
        }
        if (queryMixue) {
            sb.append("蜜雪冰城 · 榆中店：配送费 2 元，预计 25 分钟送达。");
            sb.append("在售菜品：").append(DISHES.stream()
                    .filter(d -> "mixue".equals(d.storeId()))
                    .map(d -> d.name() + "（" + d.price() + " 元）")
                    .reduce((a, b) -> a + "、" + b).orElse("暂无")).append("。\n");
        }
        if (sb.length() == 0) {
            return "没有找到该店铺，目前在营店铺为：第一食堂 · 三楼档口、蜜雪冰城 · 榆中店。";
        }
        return sb.toString().trim();
    }

    @Tool(name = "get_discount_rules", description = "查询当前满减优惠、配送费、凑单推荐等规则")
    public String getDiscountRules() {
        return "当前校园专享优惠：满 30 减 5（所选商品小计达到 30 元自动减 5 元）。"
                + "配送费 2 元，预计 25 分钟送达。"
                + "凑单推荐：卤蛋 2 元、冰豆浆 3 元、凉拌黄瓜 4 元。";
    }

    private String formatDishes(List<DishItem> dishes) {
        StringBuilder sb = new StringBuilder();
        for (DishItem dish : dishes) {
            sb.append("- ").append(dish.name()).append(" ¥").append(dish.price())
                    .append("（").append(dish.storeName()).append("，分类：").append(dish.categories()).append("）")
                    .append(dish.description()).append("\n");
        }
        return sb.toString().trim();
    }
}
