package com.seecen.backend_server.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;


/**
 * 用户的实体类：创建对象接收表中的行数据
 */
@TableName("user")
@Data   // 自动生成 getter、setter、toString
public class User {

    @TableId(type = IdType.AUTO)  // 标记主键,策略：数据库自增
    private Integer id;

    private String phone;
    private String username;
    private String password;
    private String cardNumber;
    private String avatar;
}
