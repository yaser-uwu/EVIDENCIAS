-- Ejecutar en una instancia sin la base inventario.
use master;
go
create database inventario;
go
use inventario;
go
set quoted_identifier on;
set arithabort on;
go
    create table dbo.categorias (
        id_categoria int identity(1,1) primary key,
        nombre nvarchar(100) not null unique,
        descripcion nvarchar(max) null
    );

    insert into dbo.categorias (nombre, descripcion)
    values (N'Computación', N'Equipos'),
           (N'Periféricos', N'Accesorios'),
           (N'Redes', N'Conectividad'),
           (N'Almacenamiento', N'Discos'),
           (N'Oficina', N'Suministros');
go
select * from categorias

create table proveedores(
id_proveedor int identity(1,1) primary key,
nombre nvarchar(150) not null,
telefono nvarchar(20) null,
correo nvarchar(100) null )

select * from proveedores

insert into proveedores (nombre, telefono, correo)
values
('Proveedor Andino', '0990000001', 'p1@example.com'),
('Tecnología Costa', '0990000002', 'p2@example.com'),
('Red Digital', '0990000003', 'p3@example.com'),
('Discos Ecuador', '0990000004', 'p4@example.com'),
('Oficina Central', '0990000005', NULL);

create table clientes(
    id_cliente int identity(1,1) primary key,
    nombre nvarchar(150) not null,
    cedula nvarchar(10) unique,
    correo nvarchar(100),
    activo bit not null default 1
)
select * from clientes

insert into clientes (nombre, cedula, correo, activo)
values
('Cliente 01','0000000001','cliente1@example.com',1),
('Cliente 02','0000000002','cliente2@example.com',1),
('Cliente 03','0000000003','cliente3@example.com',1),
('Cliente 04','0000000004','cliente4@example.com',1),
('Cliente 05','0000000005','cliente5@example.com',1),
('Cliente 06','0000000006','cliente6@example.com',1),
('Cliente 07','0000000007','cliente7@example.com',1),
('Cliente 08','0000000008','cliente8@example.com',1),
('Cliente 09','0000000009','cliente9@example.com',1),
('Cliente 10','0000000010','cliente10@example.com',0);

create table productos (
    id_producto int identity(1,1) primary key,
    id_categoria int not null,
    id_proveedor int not null,
    nombre nvarchar(150) not null,
    precio decimal(10,2) not null check (precio >= 0),
    stock int not null default 0 check (stock >= 0),
    estado nvarchar(8) not null default 'ACTIVO',
    fecha_registro datetime default current_timestamp,

    foreign key (id_categoria)
        references categorias(id_categoria),

    foreign key (id_proveedor)
        references proveedores(id_proveedor),

    check (estado in ('ACTIVO', 'INACTIVO'))
);

create index idx_producto_nombre
on productos(nombre);

select * from productos;

insert into productos (id_categoria, id_proveedor, nombre, precio, stock, estado)
values
(1,1,'Laptop',650,30,'ACTIVO'),
(1,1,'Monitor',150,31,'ACTIVO'),
(1,1,'Mini PC',350,32,'ACTIVO'),
(1,1,'Tablet',220,33,'ACTIVO'),
(2,2,'Teclado',25,34,'ACTIVO'),
(2,2,'Ratón',15,35,'ACTIVO'),
(2,2,'Cámara web',40,36,'ACTIVO'),
(2,2,'Audífonos',35,37,'ACTIVO'),
(3,3,'Router',60,38,'ACTIVO'),
(3,3,'Switch',45,39,'ACTIVO'),
(3,3,'Cable de red',5,40,'ACTIVO'),
(3,3,'Adaptador WiFi',20,41,'ACTIVO'),
(4,4,'SSD 500 GB',55,42,'ACTIVO'),
(4,4,'SSD 1 TB',90,43,'ACTIVO'),
(4,4,'Disco externo',75,44,'ACTIVO'),
(4,4,'Memoria USB',12,45,'ACTIVO'),
(5,5,'Papel A4',6,46,'ACTIVO'),
(5,5,'Grapadora',8,47,'ACTIVO'),
(5,5,'Calculadora',18,48,'ACTIVO'),
(5,5,'Carpeta',3,49,'INACTIVO');

create table ventas (
    id_venta int identity(1,1) primary key,
    id_cliente int not null,
    fecha datetime default current_timestamp,
    total decimal(12,2) not null default 0,

    foreign key (id_cliente)
        references clientes(id_cliente)
);

create index idx_venta_fecha
on ventas(fecha)

select * from ventas

insert into ventas (id_cliente, fecha)
values
(1,'2026-12-01T10:00:00'),
(2,'2026-12-02T10:00:00'),
(3,'2026-12-03T10:00:00'),
(4,'2026-12-04T10:00:00'),
(5,'2026-12-05T10:00:00'),
(6,'2026-12-06T10:00:00'),
(7,'2026-12-07T10:00:00'),
(8,'2026-12-08T10:00:00'),
(9,'2026-12-09T10:00:00'),
(10,'2026-12-10T10:00:00');


create table detalle_venta (
    id_detalle int identity(1,1) primary key,
    id_venta int not null,
    id_producto int not null,
    cantidad int not null check (cantidad > 0),
    precio_unitario decimal(10,2) not null check (precio_unitario >= 0),
    subtotal as cast(cantidad * precio_unitario as decimal(12,2)) persisted,

    foreign key (id_venta)
        references ventas(id_venta),

    foreign key (id_producto)
        references productos(id_producto)
);

select * from detalle_venta;

insert into detalle_venta (id_venta, id_producto, cantidad, precio_unitario)
values
(1,1,1,650),
(2,2,2,150),
(3,3,3,350),
(4,4,1,220),
(5,5,2,25),
(6,6,3,15),
(7,7,1,40),
(8,8,2,35),
(9,9,3,60),
(10,10,1,45),
(1,11,2,5),
(2,12,3,20),
(3,13,1,55),
(4,14,2,90),
(5,15,3,75),
(6,16,1,12),
(7,17,2,6),
(8,18,3,8),
(9,19,1,18),
(10,20,2,3),
(1,1,3,650),
(2,2,1,150),
(3,3,2,350),
(4,4,3,220),
(5,5,1,25);


update v
set total = (
    select coalesce(sum(d.subtotal), 0)
    from detalle_venta d
    where d.id_venta = v.id_venta
)
from ventas v

select * from ventas



go
create view vista_inventario as
select
    p.id_producto,
    p.nombre,
    c.nombre as categoria,
    p.stock,
    p.precio,
    p.stock * p.precio as valor
from productos p
join categorias c
    on p.id_categoria = c.id_categoria;


go
   select * from vista_inventario;



go
create procedure consultar_ventas_cliente
    @p_cliente int
as
begin
    select * from ventas
    where id_cliente = @p_cliente
    order by fecha;
end

go
exec consultar_ventas_cliente 1;


go
create trigger trg_detalle_insert
on detalle_venta
after insert
as
begin
    update v
    set total = v.total + i.subtotal
    from ventas v
    join (
        select id_venta, sum(subtotal) as subtotal
        from inserted
        group by id_venta
    ) i on v.id_venta = i.id_venta;
end



go
create trigger trg_detalle_delete
on detalle_venta
after delete
as
begin
    update v
    set total = v.total - d.subtotal
    from ventas v
    join (
        select id_venta, sum(subtotal) as subtotal
        from deleted
        group by id_venta
    ) d on v.id_venta = d.id_venta;
end



go
create trigger trg_detalle_update
on detalle_venta
after update
as
begin
    update v
    set total = v.total - d.subtotal
    from ventas v
    join (
        select id_venta, sum(subtotal) as subtotal
        from deleted
        group by id_venta
    ) d on v.id_venta = d.id_venta;

    update v
    set total = v.total + i.subtotal
    from ventas v
    join (
        select id_venta, sum(subtotal) as subtotal
        from inserted
        group by id_venta
    ) i on v.id_venta = i.id_venta;
end


go
select 'categorias' as tabla, count(*) as registros from categorias
union all
select 'proveedores', count(*) from proveedores
union all
select 'clientes', count(*) from clientes
union all
select 'productos', count(*) from productos
union all
select 'ventas', count(*) from ventas
union all
select 'detalle_venta', count(*) from detalle_venta;

select sum(total) as total_ventas
from ventas;

select sum(stock * precio) as valor_inventario
from productos;
