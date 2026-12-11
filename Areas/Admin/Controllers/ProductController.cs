using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.IO;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using WebAppToy.Models;

namespace WebAppToy.Areas.Admin.Controllers
{
    public class ProductController : Controller
    {
        private GalacticToy_DbContext db = new GalacticToy_DbContext();
        private static readonly string[] AllowedExtensions = { ".jpg", ".jpeg", ".png", ".gif", ".webp" };

        // GET: Admin/Product
        public ActionResult Index(string search, int? catId)
        {
            var query = db.Products.Include(p => p.Category).AsQueryable();

            if (!string.IsNullOrWhiteSpace(search))
            {
                string kw = search.Trim();
                query = query.Where(p => p.ProName.Contains(kw));
                ViewBag.Search = kw;
            }

            if (catId.HasValue)
            {
                query = query.Where(p => p.CatId == catId.Value);
                ViewBag.SelectedCatId = catId.Value;
            }

            ViewBag.Categories = new SelectList(db.Categories.OrderBy(c => c.Id), "Id", "CatName", catId);
            return View(query.OrderBy(p => p.ProId).ToList());
        }

        // GET: Admin/Product/Details/5
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            Product product = db.Products.Include(p => p.Category).FirstOrDefault(p => p.ProId == id);
            if (product == null)
            {
                return HttpNotFound();
            }
            return View(product);
        }

        // GET: Admin/Product/Create
        public ActionResult Create()
        {
            ViewBag.CatId = new SelectList(db.Categories.OrderBy(c => c.Id), "Id", "CatName");
            return View();
        }

        // POST: Admin/Product/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create(
            [Bind(Include = "ProId,ProName,ProImage,ProImage2,ProImage3,ProPrice,ProOldPrice,ProShortDescription,ProLongDescription,CatId")] Product product,
            HttpPostedFileBase imageFile,
            HttpPostedFileBase imageFile2,
            HttpPostedFileBase imageFile3)
        {
            ValidateProduct(product);
            product.ProImage = SaveUploadedToyImage(imageFile, product.ProImage, "ProImage");
            product.ProImage2 = SaveUploadedToyImage(imageFile2, product.ProImage2, "ProImage2");
            product.ProImage3 = SaveUploadedToyImage(imageFile3, product.ProImage3, "ProImage3");

            if (ModelState.IsValid)
            {
                db.Products.Add(product);
                db.SaveChanges();
                TempData["SuccessMessage"] = "Product created successfully.";
                return RedirectToAction("Index");
            }

            ViewBag.CatId = new SelectList(db.Categories.OrderBy(c => c.Id), "Id", "CatName", product.CatId);
            return View(product);
        }

        // GET: Admin/Product/Edit/5
        public ActionResult Edit(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            Product product = db.Products.Find(id);
            if (product == null)
            {
                return HttpNotFound();
            }
            ViewBag.CatId = new SelectList(db.Categories.OrderBy(c => c.Id), "Id", "CatName", product.CatId);
            return View(product);
        }

        // POST: Admin/Product/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit(
            [Bind(Include = "ProId,ProName,ProImage,ProImage2,ProImage3,ProPrice,ProOldPrice,ProShortDescription,ProLongDescription,CatId")] Product product,
            HttpPostedFileBase imageFile,
            HttpPostedFileBase imageFile2,
            HttpPostedFileBase imageFile3)
        {
            ValidateProduct(product);
            product.ProImage = SaveUploadedToyImage(imageFile, product.ProImage, "ProImage");
            product.ProImage2 = SaveUploadedToyImage(imageFile2, product.ProImage2, "ProImage2");
            product.ProImage3 = SaveUploadedToyImage(imageFile3, product.ProImage3, "ProImage3");

            if (ModelState.IsValid)
            {
                db.Entry(product).State = EntityState.Modified;
                db.SaveChanges();
                TempData["SuccessMessage"] = "Product updated successfully.";
                return RedirectToAction("Index");
            }

            ViewBag.CatId = new SelectList(db.Categories.OrderBy(c => c.Id), "Id", "CatName", product.CatId);
            return View(product);
        }

        // GET: Admin/Product/Delete/5
        public ActionResult Delete(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            Product product = db.Products.Include(p => p.Category).FirstOrDefault(p => p.ProId == id);
            if (product == null)
            {
                return HttpNotFound();
            }
            return View(product);
        }

        // POST: Admin/Product/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            Product product = db.Products.Include(p => p.Category).FirstOrDefault(p => p.ProId == id);
            if (product == null)
            {
                return HttpNotFound();
            }

            if (db.OrderDetails.Any(od => od.ProductId == id))
            {
                ViewBag.DeleteError = "Cannot delete this product because it is already referenced in existing order details.";
                return View(product);
            }

            db.Products.Remove(product);
            db.SaveChanges();
            TempData["SuccessMessage"] = "Product deleted successfully.";
            return RedirectToAction("Index");
        }

        private void ValidateProduct(Product product)
        {
            if (string.IsNullOrWhiteSpace(product.ProName))
            {
                ModelState.AddModelError("ProName", "Product name is required.");
            }
            else
            {
                product.ProName = product.ProName.Trim();
                if (product.ProName.Length > 100)
                {
                    ModelState.AddModelError("ProName", "Product name cannot exceed 100 characters.");
                }
            }

            if (product.ProPrice < 0)
            {
                ModelState.AddModelError("ProPrice", "Price must be greater than or equal to 0.");
            }

            if (product.ProOldPrice.HasValue && product.ProOldPrice.Value < 0)
            {
                ModelState.AddModelError("ProOldPrice", "Old price must be greater than or equal to 0.");
            }

            if (!string.IsNullOrEmpty(product.ProShortDescription) && product.ProShortDescription.Length > 250)
            {
                ModelState.AddModelError("ProShortDescription", "Short description cannot exceed 250 characters.");
            }
        }

        private string SaveUploadedToyImage(HttpPostedFileBase file, string existingValue, string fieldKey)
        {
            if (file == null || file.ContentLength <= 0)
            {
                return string.IsNullOrWhiteSpace(existingValue) ? null : existingValue.Trim();
            }

            string ext = Path.GetExtension(file.FileName ?? "").ToLowerInvariant();
            if (!AllowedExtensions.Contains(ext))
            {
                ModelState.AddModelError(fieldKey, "Only .jpg, .jpeg, .png, .gif, or .webp images are allowed.");
                return existingValue;
            }

            string rawName = Path.GetFileNameWithoutExtension(file.FileName) ?? "toy";
            string safeBase = string.Concat(rawName.Where(ch => char.IsLetterOrDigit(ch) || ch == '-' || ch == '_'));
            if (string.IsNullOrEmpty(safeBase))
            {
                safeBase = "toy";
            }
            string fileName = safeBase + "_" + DateTime.Now.ToString("yyyyMMddHHmmss") + ext;
            string relativePath = "Toy/" + fileName;
            if (relativePath.Length > 100)
            {
                relativePath = "Toy/" + DateTime.Now.ToString("yyyyMMddHHmmssfff") + ext;
                fileName = relativePath.Substring(4);
            }

            string folderPath = Server.MapPath("~/images/Toy");
            if (!Directory.Exists(folderPath))
            {
                Directory.CreateDirectory(folderPath);
            }
            file.SaveAs(Path.Combine(folderPath, fileName));
            return relativePath;
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                db.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
